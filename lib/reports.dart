import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ephemeris.dart';

Future<bool> exportText(String name, String text) async {
  final bytes = Uint8List.fromList(utf8.encode(text));
  final path = await FilePicker.platform.saveFile(fileName: name, bytes: bytes);
  if (path == null) return false;
  if (!Platform.isAndroid && !Platform.isIOS)
    await File(path).writeAsBytes(bytes, flush: true);
  return true;
}

String positions(Iterable<Planet> points) =>
    points.map((p) => '${p.name}  ${p.longitude}°  ${p.speed}°/g').join('\n');
String chartText(ChartData c) =>
    'ASC ${c.asc}°  MC ${c.mc}°\nEvler (°) ${c.houses.join(", ")}\n${positions(c.planets)}';

class ReportContext extends InheritedWidget {
  final String header;
  ReportContext({
    super.key,
    required String profile,
    required DateTime birth,
    required String system,
    required EngineSettings settings,
    required Map<int, double> orbs,
    required super.child,
  }) : header =
           'Natal referans • $profile • UTC ${birth.toIso8601String()}\nSwiss Ephemeris / ${settings.mode.name} ${settings.mode == EphemerisMode.jpl ? settings.jplFile : ""} • ${settings.ayanamsa?.name ?? "Tropikal"} • ${settings.nodeMode.name}\nEvler $system • ortalama ${settings.meanHouses} • natal orblar (°) $orbs';
  @override
  bool updateShouldNotify(ReportContext old) => header != old.header;
}

class ReportButton extends StatelessWidget {
  final String title;
  final String Function() body;
  const ReportButton(this.title, this.body, {super.key});
  @override
  Widget build(BuildContext context) {
    final header =
        context.dependOnInheritedWidgetOfExactType<ReportContext>()?.header;
    return OutlinedButton.icon(
      icon: const Icon(Icons.description_outlined),
      label: const Text('Raporu aç'),
      onPressed:
          header == null
              ? null
              : () => openReport(context, '$title\n$header\n${body()}', true),
    );
  }
}

const reportPrefix = 'research.report.v1.';
Future<void> openReport(BuildContext context, String text, bool fresh) =>
    showDialog<void>(
      context: context,
      builder:
          (c) => AlertDialog(
            content: SingleChildScrollView(child: SelectableText(text)),
            actions: [
              for (final format in [if (fresh) 'Kaydet', 'TXT', 'JSON'])
                TextButton(
                  onPressed: () async {
                    try {
                      final id = DateTime.now().toUtc().microsecondsSinceEpoch;
                      if (format == 'Kaydet') {
                        final prefs = await SharedPreferences.getInstance();
                        if (!await prefs.setString('$reportPrefix$id', text))
                          throw StateError('storage');
                      } else if (!await exportText(
                        'astro-$id.${format.toLowerCase()}',
                        format == 'TXT'
                            ? text
                            : jsonEncode({'version': 1, 'report': text}),
                      ))
                        return;
                      if (c.mounted) Navigator.pop(c);
                    } catch (_) {
                      if (c.mounted)
                        ScaffoldMessenger.of(c).showSnackBar(
                          const SnackBar(content: Text('Rapor yazılamadı.')),
                        );
                    }
                  },
                  child: Text(format),
                ),
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Kapat'),
              ),
            ],
          ),
    );

class ReportArchive extends StatelessWidget {
  const ReportArchive({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: SharedPreferences.getInstance(),
    builder: (c, s) {
      if (!s.hasData)
        return Text(s.hasError ? 'Arşiv okunamadı' : 'Yükleniyor…');
      final prefs = s.data!;
      final keys =
          prefs.getKeys().where((k) => k.startsWith(reportPrefix)).toList()
            ..sort((a, b) => b.compareTo(a));
      return Column(
        children: [
          Text('Cihazdaki raporlar (${keys.length})'),
          for (final key in keys)
            ListTile(
              title: Text(prefs.getString(key)!.split('\n').take(2).join('\n')),
              onTap: () => openReport(c, prefs.getString(key)!, false),
            ),
        ],
      );
    },
  );
}
