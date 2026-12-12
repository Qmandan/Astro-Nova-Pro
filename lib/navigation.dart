import 'package:flutter/material.dart';

enum Section {
  home('Ana Sayfa', Icons.home_outlined),
  profiles('Kişi Profilleri', Icons.people_outline),
  natal('Doğum Haritası', Icons.explore_outlined),
  forecast('Öngörüm', Icons.timeline),
  uranian('Uranyen Astroloji', Icons.radar),
  relationship('İlişki Analizi', Icons.compare_arrows),
  catalog('Asteroitler ve Sabit Yıldızlar', Icons.star_outline),
  rectification('Rektifikasyon', Icons.schedule, false),
  horary('Horary ve Electional', Icons.hourglass_empty, false),
  geography('Astrokartografi', Icons.public, false),
  medical('Medikal Astroloji', Icons.health_and_safety_outlined, false),
  advanced('İleri Astroloji', Icons.hub_outlined),
  charts('Grafikler', Icons.show_chart),
  reports('Raporlar', Icons.description_outlined),
  events('Gökyüzü Olayları', Icons.nights_stay_outlined),
  settings('Ayarlar', Icons.settings_outlined);

  final String label;
  final IconData icon;
  final bool available;
  const Section(this.label, this.icon, [this.available = true]);
}

class ModuleMenu extends StatelessWidget {
  final ValueChanged<Section> select;
  const ModuleMenu(this.select, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final colors = Theme.of(context).colorScheme;
      final items = Section.values.skip(1).take(14).toList();
      final active = items.where((item) => item.available);
      final width = (c.maxWidth - 12) / 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Astroloji araçları',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in active)
                SizedBox(
                  width: width,
                  child: Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => select(item),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(item.icon, color: colors.primary, size: 28),
                            const SizedBox(height: 8),
                            Text(item.label,
                                style: Theme.of(context).textTheme.titleSmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Gelecek sürümler',
              style: Theme.of(context).textTheme.titleMedium),
          for (final item in items.where((item) => !item.available))
            ListTile(
              enabled: false,
              leading: Icon(item.icon),
              title: Text(item.label),
              subtitle: const Text('Geliştirilecek'),
            ),
        ],
      );
    },
  );
}

class ShortcutsBar extends StatelessWidget {
  final ValueChanged<Section> select;
  final Section section;
  const ShortcutsBar(this.section, this.select, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Row(
        children: [
          for (final item in Section.values.take(4))
            Expanded(
              child: InkWell(
                onTap: () => select(item),
                child: Semantics(
                  selected: section == item,
                  button: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 2,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          color:
                              section == item
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                        ),
                        Text(
                          switch (item) {
                            Section.profiles => 'Profiller',
                            Section.natal => 'Haritalar',
                            _ => item.label,
                          },
                          style: Theme.of(context).textTheme.labelMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
