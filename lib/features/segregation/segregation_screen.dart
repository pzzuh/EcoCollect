import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/segregation_download_provider.dart';

enum SegCategory { plastic, paper, organic, metal, glass }

class SegregationScreen extends ConsumerStatefulWidget {
  const SegregationScreen({super.key});

  @override
  ConsumerState<SegregationScreen> createState() => _SegregationScreenState();
}

class _SegregationScreenState extends ConsumerState<SegregationScreen> {
  final _search = TextEditingController();
  SegCategory _category = SegCategory.plastic;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    final downloaded = ref.watch(segregationDownloadProvider).downloaded;

    final items = _itemsFor(_category)
        .where((i) => i.name.toLowerCase().contains(_search.text.trim().toLowerCase()))
        .toList();
    final availableOffline = downloaded.contains(_category.name);

    return Scaffold(
      appBar: AppBar(title: const Text('Segregation Guide')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Segregation Guide', style: titleStyle),
            const SizedBox(height: 6),
            const Text('Find the right bin for each item', style: TextStyle(color: AppColors.subtext)),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search items (e.g., bottle, paper, banana peel)',
              ),
            ),
            const SizedBox(height: 12),
            _CategoryTabs(
              value: _category,
              onChanged: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: availableOffline
                        ? null
                        : () async {
                            await Future<void>.delayed(const Duration(milliseconds: 600));
                            if (!context.mounted) return;
                            await ref.read(segregationDownloadProvider.notifier).markDownloaded(_category.name);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Downloaded for offline use.')),
                            );
                          },
                    icon: const Icon(Icons.download),
                    label: Text(availableOffline ? 'Available Offline' : 'Download for Offline Use'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (availableOffline)
              const _OfflineTag()
            else
              const SizedBox.shrink(),
            const SizedBox(height: 8),
            ...items.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _GuideCard(item: i),
                )),
          ],
        ),
      ),
    );
  }
}

class _OfflineTag extends StatelessWidget {
  const _OfflineTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.30)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.green),
          SizedBox(width: 8),
          Text('Available Offline', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.green)),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({required this.value, required this.onChanged});

  final SegCategory value;
  final ValueChanged<SegCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(SegCategory c, String label, IconData icon) {
      final selected = value == c;
      return ChoiceChip(
        selected: selected,
        onSelected: (_) => onChanged(c),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? AppColors.green : AppColors.subtext),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        selectedColor: AppColors.mint,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w900,
          color: selected ? AppColors.green : AppColors.subtext,
        ),
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.green : AppColors.border)),
        backgroundColor: Colors.white,
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: MediaQuery.of(context).size.width > 600 ? 12 : 10,
        children: [
          tab(SegCategory.plastic, 'Plastic', Icons.local_drink_outlined),
          tab(SegCategory.paper, 'Paper', Icons.description_outlined),
          tab(SegCategory.organic, 'Organic', Icons.eco_outlined),
          tab(SegCategory.metal, 'Metal', Icons.construction_outlined),
          tab(SegCategory.glass, 'Glass', Icons.wine_bar_outlined),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.item});

  final _SegItem item;

  @override
  Widget build(BuildContext context) {
    final (bin, color, icon) = item.bin;
    return EcoCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('Correct bin: $bin', style: const TextStyle(color: AppColors.subtext)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.subtext),
        ],
      ),
    );
  }
}

typedef _BinInfo = (String label, Color color, IconData icon);

class _SegItem {
  _SegItem(this.name, this.bin);
  final String name;
  final _BinInfo bin;
}

List<_SegItem> _itemsFor(SegCategory c) {
  const bio = ('Biodegradable', AppColors.biodegradable, Icons.eco);
  const rec = ('Recyclable', AppColors.recyclable, Icons.recycling);
  const res = ('Residual', AppColors.residual, Icons.delete_outline);
  const haz = ('Hazardous', AppColors.hazardous, Icons.warning_amber);

  return switch (c) {
    SegCategory.plastic => [
        _SegItem('Plastic bottle (clean)', rec),
        _SegItem('Plastic wrapper (sachets)', res),
        _SegItem('Plastic container (washed)', rec),
      ],
    SegCategory.paper => [
        _SegItem('Newspaper', rec),
        _SegItem('Cardboard', rec),
        _SegItem('Tissue / used paper', res),
      ],
    SegCategory.organic => [
        _SegItem('Banana peel', bio),
        _SegItem('Food scraps', bio),
        _SegItem('Leaves / yard waste', bio),
      ],
    SegCategory.metal => [
        _SegItem('Aluminum can', rec),
        _SegItem('Rusty tin can', rec),
        _SegItem('Broken sharp metal', haz),
      ],
    SegCategory.glass => [
        _SegItem('Glass bottle', rec),
        _SegItem('Broken glass', haz),
        _SegItem('Mirror shards', haz),
      ],
  };
}

