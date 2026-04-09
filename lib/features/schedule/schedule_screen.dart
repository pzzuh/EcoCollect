import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:ecocollect/app/widgets/eco_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../state/connectivity_provider.dart';
import '../../state/settings_provider.dart';

enum WasteType { biodegradable, recyclable, residual, hazardous }

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _modeIndex = 0; // 0 online, 1 offline

  void _onToggleSms(bool v) async {
    await ref.read(settingsProvider.notifier).setSmsReminders(v);
    if (!v) return;
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SMS reminders enabled'),
        content: const Text('You will receive schedule reminders via SMS even without internet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    final offline = ref.watch(isOfflineProvider);
    final smsReminders = ref.watch(settingsProvider.select((s) => s.smsReminders));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Collection Schedule', style: titleStyle),
          const SizedBox(height: 6),
          const Text('Plan your waste disposal', style: TextStyle(color: AppColors.subtext)),
          const SizedBox(height: 14),
          EcoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(offline ? Icons.cloud_off : Icons.wifi, color: offline ? AppColors.hazardous : AppColors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _modeIndex == 0 ? 'Online - Synced with server' : 'Offline - Saved schedule',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (offline)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.hazardous.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.hazardous.withValues(alpha: 0.25)),
                    ),
                    child: const Text(
                      'Offline',
                      style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.hazardous),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;
                return ToggleButtons(
                  isSelected: [_modeIndex == 0, _modeIndex == 1],
                  onPressed: (i) => setState(() => _modeIndex = i),
                  borderRadius: BorderRadius.circular(12),
                  constraints: BoxConstraints(
                    minHeight: 44,
                    minWidth: isWide ? 160 : 140,
                  ),
                  fillColor: AppColors.mint,
                  selectedColor: AppColors.green,
                  color: AppColors.subtext,
                  children: const [
                    Text('Online Sync Mode'),
                    Text('Offline Saved'),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          EcoCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.notifications_none, color: AppColors.green),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SMS Reminders', style: TextStyle(fontWeight: FontWeight.w900)),
                      SizedBox(height: 2),
                      Text('Get notified via text message', style: TextStyle(color: AppColors.subtext)),
                    ],
                  ),
                ),
                Switch(
                  value: smsReminders,
                  onChanged: _onToggleSms,
                  activeThumbColor: AppColors.green,
                  activeTrackColor: AppColors.green.withValues(alpha: 0.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Receive schedule reminders via SMS even without internet.',
            style: TextStyle(color: AppColors.subtext, fontSize: 12),
          ),
          const SizedBox(height: 18),
          const Text('This Week', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 12),
          ..._buildWeekCards(),
        ],
      ),
    );
  }

  /// Returns the Monday of the current week.
  DateTime _currentWeekMonday() {
    final now = DateTime.now();
    return now.subtract(Duration(days: now.weekday - 1));
  }

  List<Widget> _buildWeekCards() {
    final monday = _currentWeekMonday();
    final dayFmt = DateFormat('MMM d');

    const scheduleMap = <int, List<WasteType>>{
      0: [WasteType.recyclable],                          // Monday
      1: [WasteType.residual],                             // Tuesday
      2: [WasteType.biodegradable],                        // Wednesday
      3: [WasteType.biodegradable, WasteType.recyclable],  // Thursday
      4: [WasteType.hazardous],                            // Friday
    };

    const dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

    final cards = <Widget>[];
    for (var i = 0; i < 5; i++) {
      final date = monday.add(Duration(days: i));
      if (i > 0) cards.add(const SizedBox(height: 12));
      cards.add(
        _DayCard(
          day: dayNames[i],
          date: dayFmt.format(date),
          types: scheduleMap[i] ?? [],
          onTapType: _showWasteDetails,
        ),
      );
    }
    return cards;
  }

  void _showWasteDetails(WasteType type) {
    final (label, color, details) = switch (type) {
      WasteType.biodegradable => ('Biodegradable', AppColors.biodegradable, 'Food scraps, yard waste, compostables.'),
      WasteType.recyclable => ('Recyclable', AppColors.recyclable, 'Clean plastics, paper, metal cans, glass.'),
      WasteType.residual => ('Residual', AppColors.residual, 'Non-recyclable household waste.'),
      WasteType.hazardous => ('Hazardous', AppColors.hazardous, 'Batteries, chemicals, e-waste, sharp objects.'),
    };

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: Text(details),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.date,
    required this.types,
    required this.onTapType,
  });

  final String day;
  final String date;
  final List<WasteType> types;
  final void Function(WasteType) onTapType;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(day, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 2),
          Text(date, style: const TextStyle(color: AppColors.subtext)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: types
                .map((t) => EcoPill(
                      label: _labelFor(t),
                      color: _colorFor(t),
                      onTap: () => onTapType(t),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  static String _labelFor(WasteType t) => switch (t) {
        WasteType.biodegradable => 'Biodegradable',
        WasteType.recyclable => 'Recyclable',
        WasteType.residual => 'Residual',
        WasteType.hazardous => 'Hazardous',
      };

  static Color _colorFor(WasteType t) => switch (t) {
        WasteType.biodegradable => AppColors.biodegradable,
        WasteType.recyclable => AppColors.recyclable,
        WasteType.residual => AppColors.residual,
        WasteType.hazardous => AppColors.hazardous,
      };
}

