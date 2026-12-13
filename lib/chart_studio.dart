import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'analysis.dart';
import 'catalog_wheel.dart';
import 'chart_layers.dart';
import 'chart_style.dart';
import 'chart_session.dart';
import 'hamburg.dart';
import 'layered_chart_wheel.dart';
import 'midpoints.dart';

class ChartStudio extends StatefulWidget {
  final ChartRequest request;
  final Future<ChartScene> Function(
    ChartRequest,
    List<Kind>,
    Kind,
    DateTime,
    bool,
    bool,
    bool Function(),
  )
  loader;
  const ChartStudio(this.request, {super.key, this.loader = loadScene});
  @override
  State<ChartStudio> createState() => _Studio();
}

class _Studio extends State<ChartStudio> with WidgetsBindingObserver {
  late DateTime target;
  late List<Kind> selected;
  Kind reference = Kind.natal;
  ChartScene? scene;
  Timer? timer;
  int revision = 0;
  bool refreshing = false;
  bool touchTime = false;
  double? dragAngle;
  double dragRemainder = 0;
  Timer? dragRefresh;
  DateTime? renderedTarget;
  bool get canScrub => touchTime && selected.contains(Kind.transit);
  String error = '';
  bool extras = false, pairs = false, expanded = false, showAspects = true;
  double period = 360, interval = 90, orb = 1;
  bool uranian = false;
  bool lightChart = true;
  double? manual;
  String? follow;
  StepUnit unit = StepUnit.gun;
  final hidden = <String>{};
  final palette = <Kind, Color>{};
  final zoom = TransformationController();
  static const pref = 'chart.display.hiddenHamburg.v1';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reset();
  }

  @override
  void didUpdateWidget(ChartStudio old) {
    super.didUpdateWidget(old);
    if (old.request != widget.request) reset();
  }

  void cancelDragRefresh() {
    dragRefresh?.cancel();
    dragRefresh = null;
  }

  void reset() {
    pause();
    cancelDragRefresh();
    dragAngle = null;
    dragRemainder = 0;
    touchTime = false;
    renderedTarget = null;
    follow = null;
    manual = null;
    reference = Kind.natal;
    zoom.value = Matrix4.identity();
    selected = [Kind.natal, if (widget.request.partner case final p?) p.kind];
    target = DateTime.now().toUtc().copyWith(
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    refresh();
  }

  void pause() {
    timer?.cancel();
    timer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      if (timer != null) setState(pause);
      scrubEnd();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    revision++;
    pause();
    cancelDragRefresh();
    zoom.dispose();
    super.dispose();
  }

  Future<void> refresh({bool retainScene = false}) async {
    cancelDragRefresh();
    final requestedTarget = target;
    final id = ++revision;
    bool current() => mounted && id == revision;
    setState(() {
      if (!retainScene) scene = null;
      refreshing = true;
      error = '';
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!current()) return;
      final result = await widget.loader(
        widget.request,
        List.unmodifiable(selected),
        reference,
        requestedTarget,
        extras,
        pairs,
        current,
      );
      if (!current()) return;
      setState(() {
        hidden
          ..clear()
          ..addAll(prefs.getStringList(pref) ?? []);
        scene = result;
        renderedTarget = requestedTarget;
        refreshing = false;
        if (follow != null && !result.marks.any((m) => m.key == follow)) {
          follow = null;
          error = 'Referans artık mevcut değil';
        }
      });
    } catch (e) {
      if (current())
        setState(() {
          pause();
          refreshing = false;
          if (retainScene && renderedTarget != null && target == requestedTarget) {
            target = renderedTarget!;
          }
          error = '$e';
        });
    }
  }

  void step(int n) {
    final next = advanceUtc(target, unit, n);
    if (next.year < 1 || next.year > 9999) {
      setState(() {
        pause();
        error = 'Tarih 1–9999 arasında olmalı';
      });
      return;
    }
    target = next;
    refresh(retainScene: true);
  }

  Future<void> chooseTime() async {
    setState(pause);
    final date = await showDatePicker(
      context: context,
      initialDate: target,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(target),
    );
    if (!mounted || time == null) return;
    target = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    refresh(retainScene: true);
  }

  Future<void> manualAxis() async {
    setState(pause);
    final form = GlobalKey<FormState>();
    final start =
        manual ??
        scene?.marks.where((m) => m.key == follow).firstOrNull?.longitude ??
        0;
    int deg = start.floor(),
        minute = ((start % 1) * 60 + 1e-9).floor().clamp(0, 59);
    final result = await showDialog<double>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Ekliptik boylam'),
            content: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final d in [true, false])
                    TextFormField(
                      initialValue: '${d ? deg : minute}',
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: d ? 'Derece (0–359)' : 'Dakika (0–59)',
                      ),
                      validator: (s) {
                        final n = int.tryParse(s ?? '');
                        if (n == null || n < 0 || n >= (d ? 360 : 60))
                          return 'Aralık dışında';
                        if (d) {
                          deg = n;
                        } else {
                          minute = n;
                        }
                        return null;
                      },
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (form.currentState!.validate())
                    Navigator.pop(ctx, deg + minute / 60);
                },
                child: const Text('Uygula'),
              ),
            ],
          ),
    );
    if (mounted && result != null)
      setState(() {
        manual = result;
        follow = null;
      });
  }

  Future<void> inspect(List<ChartMark> list, ChartScene current) async {
    if (list.isEmpty || refreshing) return;
    setState(pause);
    final m =
        list.length == 1
            ? list.single
            : await showModalBottomSheet<ChartMark>(
              context: context,
              builder:
                  (ctx) => SafeArea(
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder:
                          (_, i) => ListTile(
                            title: Text(list[i].name),
                            subtitle: Text(
                              '${list[i].layer.label} • ${degree(list[i].longitude)}',
                            ),
                            onTap: () => Navigator.pop(ctx, list[i]),
                          ),
                    ),
                  ),
            );
    if (!mounted || m == null || scene != current) return;
    final house = houseOf(m.longitude, m.layer.houses);
    await showFactorInfo(
      context,
      m.id,
      m.name,
      [
        '${m.symbol} • ${m.layer.label} • ${m.layer.kind == Kind.composite ? "Sentetik" : m.layer.utc}',
        if (m.detail != null) m.detail!,
        if (m.number != null) 'Katalog No: ${m.number}',
        '${degree(m.longitude)} • $house. ev${m.motion}',
        'Kadran $period° • ${normalize(m.longitude, period).toStringAsFixed(4)}°',
      ].join('\n'),
      number: m.number,
      reference: () => setAxis(m, current),
    );
  }

  void setAxis(ChartMark mark, ChartScene current) {
    if (!mounted || scene != current || refreshing) return;
    pause();
    follow = mark.key;
    manual = null;
    if (reference != mark.layer.kind) {
      reference = mark.layer.kind;
      refresh();
    } else {
      setState(() {});
    }
  }

  void scrubStart(Offset p, Size size) {
    final d = p - size.center(Offset.zero);
    dragAngle = d.distance < size.width * .18 ? null : math.atan2(d.dy, d.dx);
    dragRemainder = 0;
    setState(pause);
  }

  void scrubUpdate(Offset p, Size size) {
    final d = p - size.center(Offset.zero);
    if (d.distance < size.width * .18) { dragAngle = null; return; }
    final angle = math.atan2(d.dy, d.dx);
    final previous = dragAngle;
    dragAngle = angle;
    if (previous == null) return;
    var delta = angle - previous;
    if (delta > math.pi) delta -= 2 * math.pi;
    if (delta < -math.pi) delta += 2 * math.pi;
    dragRemainder += delta / (math.pi / 12);
    final steps = dragRemainder.truncate();
    if (steps == 0) return;
    dragRemainder -= steps;
    final next = advanceUtc(target, unit, steps);
    if (next.year < 1 || next.year > 9999) return;
    setState(() => target = next);
    dragRefresh ??= Timer(const Duration(milliseconds: 100), () {
      dragRefresh = null;
      if (mounted) refresh(retainScene: true);
    });
  }

  void scrubEnd() {
    dragAngle = null;
    if (dragRefresh != null) {
      cancelDragRefresh();
      refresh(retainScene: true);
    }
  }

  Widget wheel(LayeredChartWheel painter, ChartScene current) => LayoutBuilder(
    builder: (context, c) {
      final size = Size.square(c.biggest.shortestSide);
      final unplaced = painter.unplacedCount(size);
      return Center(
        child: SizedBox.fromSize(
          size: size,
          child: InteractiveViewer(
            transformationController: zoom,
            maxScale: 7,
            panEnabled: !canScrub,
            scaleEnabled: !canScrub,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: canScrub ? (e) => scrubStart(e.localPosition, size) : null,
              onPanUpdate: canScrub ? (e) => scrubUpdate(e.localPosition, size) : null,
              onPanEnd: canScrub ? (_) => scrubEnd() : null,
              onPanCancel: canScrub ? scrubEnd : null,
              onTapUp:
                  (e) => inspect(painter.hits(size, e.localPosition), current),
              child: Semantics(
                label: unplaced == 0
                    ? 'Astroloji haritası'
                    : 'Astroloji haritası. $unplaced gösterge etiketi sığmadı; gösterge listesinden erişilebilir.',
                child: ColoredBox(
                  color: painter.style.background,
                  child: CustomPaint(painter: painter),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget chartIdentity(ChartRequest r) {
    final birth = r.natal.utc.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${two(birth.day)}.${two(birth.month)}.${birth.year}';
    final time = '${two(birth.hour)}:${two(birth.minute)}';
    final style = lightChart ? ChartStyle.light : ChartStyle.dark;
    return ColoredBox(
      color: style.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r.profile.isEmpty ? 'Doğum haritası' : r.profile,
                style: TextStyle(color: style.text, fontSize: 16, fontWeight: FontWeight.w600)),
            Text('$date • $time UTC', style: TextStyle(color: style.text)),
            Text('${r.lat.abs().toStringAsFixed(4)}° ${r.lat < 0 ? "S" : "N"} • ${r.lon.abs().toStringAsFixed(4)}° ${r.lon < 0 ? "W" : "E"}',
                style: TextStyle(color: style.text, fontSize: 12)),
            Text('${r.natal.settings.ayanamsa?.name ?? "Tropikal"} • ${r.system} • ${r.natal.settings.mode.name}',
                style: TextStyle(color: style.text, fontSize: 12)),
            if (selected.any((k) => k != Kind.natal))
              Text('Hedef UTC: ${target.toIso8601String()}', style: TextStyle(color: style.text, fontSize: 12)),
            if (renderedTarget != null && renderedTarget != target)
              Text('Gösterilen UTC: ${renderedTarget!.toIso8601String()}', style: TextStyle(color: style.text, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget periodMenu(
    String label,
    double value,
    ValueChanged<double> change,
  ) => DropdownButton<double>(
    value: value,
    items: [
      for (final d in dialPeriods)
        DropdownMenuItem(
          value: d,
          child: Text(
            '$label ${d.toString().replaceAll(RegExp(r'\.0$'), '').replaceAll(".", ",")}°',
          ),
        ),
    ],
    onChanged: (v) => setState(() => change(v!)),
  );
  @override
  Widget build(BuildContext context) {
    final r = widget.request, s = scene;
    final kinds = {...methods, if (r.partner case final p?) p.kind: p.label};
    final visible = [
      if (s != null)
        for (final m in s.marks)
          if (!m.id.startsWith('hamburg:') || !hidden.contains(m.name)) m,
    ];
    final tracked = visible.where((m) => m.key == follow).firstOrNull;
    final pointer = manual ?? tracked?.longitude;
    final colors = [
      for (var i = 0; i < selected.length; i++)
        palette[selected[i]] ?? (lightChart ? const [Color(0xff805b16), Color(0xff235b99), Color(0xff216b43)][i] : LayeredChartWheel.colors[i]),
    ];
    final painter =
        s == null
            ? null
            : LayeredChartWheel(
              s.data,
              marks: visible,
              period: period,
              uranian: uranian,
              interval: interval,
              pointer: pointer,
              orb: orb,
              orbs: showAspects ? r.orbs : const {},
              palette: colors,
              style: lightChart ? ChartStyle.light : ChartStyle.dark,
            );
    return Scaffold(
      backgroundColor: ChartStyle.dark.background,
      appBar: AppBar(
        title: Text(r.profile.isEmpty ? 'Harita' : r.profile),
        actions: [
          if (selected.contains(Kind.transit))
            IconButton(
              tooltip: canScrub ? 'Yakınlaştırma moduna geç' : 'Dokunarak zamanı değiştir',
              isSelected: canScrub,
              onPressed: () {
                scrubEnd();
                setState(() {
                pause();
                touchTime = !touchTime;
                zoom.value = Matrix4.identity();
                });
              },
              icon: const Icon(Icons.swipe),
            ),
          IconButton(
            tooltip: lightChart ? 'Koyu harita' : 'Açık harita',
            onPressed: () => setState(() => lightChart = !lightChart),
            icon: Icon(lightChart ? Icons.dark_mode : Icons.light_mode),
          ),
          IconButton(
            tooltip: 'Ölçeği sıfırla',
            onPressed: () => zoom.value = Matrix4.identity(),
            icon: const Icon(Icons.center_focus_strong),
          ),
          IconButton(
            tooltip: 'Tam ekran',
            onPressed:
                () => setState(() {
                  pause();
                  expanded = !expanded;
                  zoom.value = Matrix4.identity();
                }),
            icon: Icon(expanded ? Icons.fullscreen_exit : Icons.fullscreen),
          ),
        ],
      ),
      body: SafeArea(
        child:
            expanded && painter != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      chartIdentity(r),
                      Expanded(child: wheel(painter, s!)),
                    ],
                  )
                : CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(12),
                      sliver: SliverList.list(
                        children: [
                          chartIdentity(r),
                          Text('Ay düğümü: ${r.natal.settings.nodeMode.name}'),
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final k in kinds.entries)
                                FilterChip(
                                  label: Text(k.value),
                                  selected: selected.contains(k.key),
                                  onSelected:
                                      (selected.contains(k.key)
                                              ? selected.length == 1
                                              : selected.length == 3)
                                          ? null
                                          : (v) {
                                            if (v) {
                                              selected.add(k.key);
                                            } else {
                                              selected.remove(k.key);
                                            }
                                            if (!selected.contains(reference))
                                              reference = selected.first;
                                            follow = null;
                                            refresh();
                                          },
                                ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: chooseTime,
                            icon: const Icon(Icons.event),
                            label: Text(
                              'Hedef UTC • ${target.toIso8601String()}',
                            ),
                          ),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              DropdownButton<StepUnit>(
                                value: unit,
                                items: [
                                  for (final u in StepUnit.values)
                                    DropdownMenuItem(
                                      value: u,
                                      child: Text(
                                        ['dakika', 'saat', 'gün', 'ay', 'yıl'][u
                                            .index],
                                      ),
                                    ),
                                ],
                                onChanged: (v) => setState(() => unit = v!),
                              ),
                              IconButton(
                                tooltip: 'Geri',
                                onPressed: () => step(-1),
                                icon: const Icon(Icons.skip_previous),
                              ),
                              IconButton(
                                tooltip: timer == null ? 'Oynat' : 'Duraklat',
                                onPressed:
                                    () => setState(() {
                                      if (timer != null) {
                                        pause();
                                        return;
                                      }
                                      timer = Timer.periodic(
                                        const Duration(seconds: 1),
                                        (_) {
                                          if (scene != null && !refreshing) step(1);
                                        },
                                      );
                                    }),
                                icon: Icon(
                                  timer == null
                                      ? Icons.play_arrow
                                      : Icons.pause,
                                ),
                              ),
                              IconButton(
                                tooltip: 'İleri',
                                onPressed: () => step(1),
                                icon: const Icon(Icons.skip_next),
                              ),
                            ],
                          ),
                          if (canScrub)
                            const Text('Haritayı dairesel sürükleyin • 15° = seçili zaman adımı'),
                          if (renderedTarget != null && renderedTarget != target)
                            Text('Gösterilen UTC: ${renderedTarget!.toIso8601String()} • güncelleniyor'),
                          const Text('Dıştan içe katmanlar • Referans seçin'),
                          for (var i = 0; i < selected.length; i++)
                            RadioListTile<Kind>(
                              dense: true,
                              value: selected[i],
                              groupValue: reference,
                              onChanged: (v) {
                                reference = v!;
                                follow = null;
                                refresh();
                              },
                              title: Text(
                                '${i + 1} • ${kinds[selected[i]]}${selected[i] == reference ? " (referans)" : ""}',
                              ),
                              subtitle: Text(
                                s == null
                                    ? '…'
                                    : s.data.layers[i].kind == Kind.composite
                                    ? 'Kompozit • sentetik'
                                    : s.data.layers[i].utc.toString(),
                              ),
                              secondary: PopupMenuButton<Color>(
                                tooltip: 'Katman rengi',
                                icon: Icon(Icons.palette, color: colors[i]),
                                onSelected:
                                    (v) => setState(
                                      () => palette[selected[i]] = v,
                                    ),
                                itemBuilder:
                                    (_) => [
                                      for (final c in [
                                        ...LayeredChartWheel.colors,
                                        Colors.purpleAccent,
                                        Colors.orangeAccent,
                                        Colors.white,
                                      ])
                                        PopupMenuItem(
                                          value: c,
                                          child: Icon(Icons.circle, color: c),
                                        ),
                                    ],
                              ),
                            ),
                          Wrap(
                            spacing: 12,
                            children: [
                              ChoiceChip(
                                label: const Text('Klasik harita'),
                                selected: !uranian && period == 360,
                                onSelected: (_) => setState(() {
                                  uranian = false;
                                  period = 360;
                                }),
                              ),
                              ChoiceChip(
                                label: const Text('Uranyen kadran'),
                                selected: uranian || period != 360,
                                onSelected: (_) => setState(() => uranian = true),
                              ),
                              periodMenu('Kadran', period, (v) {
                                period = v;
                                uranian = true;
                              }),
                              periodMenu(
                                'Eksen',
                                interval,
                                (v) => interval = v,
                              ),
                            ],
                          ),
                          if (error.isNotEmpty)
                            Text(
                              error,
                              style: const TextStyle(
                                color: Colors.orangeAccent,
                              ),
                            ),
                          if (s == null && error.isEmpty)
                            const LinearProgressIndicator(),
                          if (painter != null) ...[
                            AspectRatio(
                              aspectRatio: 1,
                              child: wheel(painter, s!),
                            ),
                            if (!uranian && period == 360)
                              CheckboxListTile(
                                value: showAspects,
                                title: const Text('Referans gezegen açıları'),
                                subtitle: const Text(
                                  'Kırmızı 90° ve 180° • Mavi diğer açılar',
                                ),
                                onChanged:
                                    (v) => setState(() => showAspects = v!),
                              ),
                          ],
                          Wrap(
                            children: [
                              TextButton(
                                onPressed: manualAxis,
                                child: const Text('Manuel eksen'),
                              ),
                              if (pointer != null)
                                TextButton(
                                  onPressed:
                                      () => setState(() {
                                        manual = null;
                                        follow = null;
                                      }),
                                  child: const Text('Ekseni kapat'),
                                ),
                            ],
                          ),
                          if (pointer != null) ...[
                            Text(
                              '${tracked?.name ?? "Manuel"} • ${degree(pointer)} • Orb ${orb.toStringAsFixed(2)}°',
                            ),
                            Slider(
                              value: orb,
                              max: 5,
                              divisions: 100,
                              onChanged: (v) => setState(() => orb = v),
                            ),
                            const Text(
                              'Pembe • seçili eksene temas eden göstergeler',
                            ),
                          ],
                          CheckboxListTile(
                            value: pairs,
                            title: const Text(
                              'Gezegen ve kişisel nokta orta noktaları',
                            ),
                            onChanged: (v) {
                              pairs = v!;
                              refresh();
                            },
                          ),
                          CheckboxListTile(
                            value: extras,
                            title: const Text(
                              'Hamburg, seçili katalog ve kayıtlı formüller',
                            ),
                            onChanged: (v) {
                              extras = v!;
                              refresh();
                            },
                          ),
                          if (extras)
                            const Text(
                              'Hamburg görünümü • Hesaplama seçimini değiştirmez',
                            ),
                          if (extras)
                            Wrap(
                              spacing: 4,
                              children: [
                                for (final name in hamburgNames)
                                  FilterChip(
                                    label: Text(name),
                                    selected: !hidden.contains(name),
                                    onSelected: (v) async {
                                      setState(() {
                                        if (v) {
                                          hidden.remove(name);
                                        } else {
                                          hidden.add(name);
                                          if (tracked?.name == name)
                                            follow = null;
                                        }
                                      });
                                      try {
                                        final prefs =
                                            await SharedPreferences.getInstance();
                                        if (!await prefs.setStringList(
                                          pref,
                                          hidden.toList(),
                                        ))
                                          throw StateError(
                                            'Görünüm kaydedilemedi',
                                          );
                                      } catch (e) {
                                        if (mounted)
                                          setState(() => error = '$e');
                                      }
                                    },
                                  ),
                              ],
                            ),
                          if (s != null) ...[
                            for (final w in s.warnings)
                              Text(
                                w,
                                style: const TextStyle(
                                  color: Colors.orangeAccent,
                                ),
                              ),
                            Text(
                              'Göstergeler (${visible.length}) • Bilgi ve eksen için dokunun',
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (s != null)
                      SliverList.builder(
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final m = visible[index];
                          return ListTile(
                            key: ValueKey(m.key),
                            leading: Icon(
                              painter!.contact(m) ? Icons.adjust : Icons.circle,
                              color: colors[s.data.layers.indexOf(m.layer)],
                              size: 16,
                            ),
                            title: Text('${m.name}${m.motion}'),
                            subtitle: Text(
                              '${m.layer.label} • ${degree(m.longitude)} • ${normalize(m.longitude, period).toStringAsFixed(3)}°',
                            ),
                            trailing: IconButton(
                              tooltip: '${m.name} • Kardinal referans',
                              icon: Icon(
                                m.key == follow
                                    ? Icons.gps_fixed
                                    : Icons.gps_not_fixed,
                              ),
                              onPressed: () => setAxis(m, s),
                            ),
                            onTap: () => inspect([m], s),
                          );
                        },
                      ),
                  ],
                ),
      ),
    );
  }
}
