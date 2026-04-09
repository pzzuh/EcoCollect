import 'package:ecocollect/app/router/app_routes.dart';
import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:ecocollect/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../state/connectivity_provider.dart';
import '../../state/report_queue_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(isOfflineProvider);
    final reportQueue = ref.watch(reportQueueProvider);
    final authState = ref.watch(authProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${authState.username ?? "User"}! 👋',
            style: Theme.of(context).appBarTheme.titleTextStyle,
          ),
          const SizedBox(height: 6),
          const Text(
            "Let's keep our community clean",
            style: TextStyle(color: AppColors.subtext, fontSize: 15),
          ),
          const SizedBox(height: 14),
          if (reportQueue.syncing)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EcoCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.sync, color: AppColors.green),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Syncing data…',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: const LinearProgressIndicator(
                        minHeight: 8,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation(AppColors.green),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          EcoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(offline ? Icons.cloud_off : Icons.wifi,
                    color: offline ? AppColors.hazardous : AppColors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    offline
                        ? 'Offline Mode - Limited features'
                        : 'Online - All features available',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (offline)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.hazardous.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: AppColors.hazardous.withValues(alpha: 0.25)),
                    ),
                    child: const Text(
                      'Offline',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.hazardous),
                    ),
                  ),
              ],
            ),
          ),
          if (reportQueue.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: EcoCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.inbox_outlined, color: AppColors.green),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Saved Offline Reports Queue',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: AppColors.green.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        '${reportQueue.items.length}',
                        style: const TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          const _NextCollectionCard(),
          const SizedBox(height: 14),
          const _CleanlinessCard(),
          const SizedBox(height: 18),
          const Text(
            'Quick Actions',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: MediaQuery.of(context).size.width > 600 ? 1.4 : 1.3,
            children: [
              _QuickAction(
                label: 'View Schedule',
                icon: Icons.calendar_month,
                bg: const Color(0xFFDDEAFE),
                iconColor: const Color(0xFF2563EB),
                onTap: () => context.go(AppRoutes.schedule),
              ),
              _QuickAction(
                label: 'Segregation Guide',
                icon: Icons.menu_book,
                bg: const Color(0xFFDCFCE7),
                iconColor: const Color(0xFF16A34A),
                onTap: () => context.push(AppRoutes.segregation),
              ),
              _QuickAction(
                label: 'Report Dumping',
                icon: Icons.warning_amber,
                bg: const Color(0xFFFEE2E2),
                iconColor: const Color(0xFFEF4444),
                onTap: () => context.go(AppRoutes.report),
              ),
              _QuickAction(
                label: 'Rewards',
                icon: Icons.emoji_events,
                bg: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFF59E0B),
                onTap: () => context.go(AppRoutes.rewards),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextCollectionCard extends StatelessWidget {
  const _NextCollectionCard();

  /// Finds the next collection day (Thursday of this week or next week).
  /// Thursday is chosen because it collects both Biodegradable + Recyclable.
  DateTime _nextCollectionDate() {
    final now = DateTime.now();
    // Thursday is weekday 4
    var daysUntilThursday = (DateTime.thursday - now.weekday) % 7;
    if (daysUntilThursday == 0 && now.hour >= 18) {
      // If it's Thursday evening, show next week's
      daysUntilThursday = 7;
    }
    return now.add(Duration(days: daysUntilThursday));
  }

  @override
  Widget build(BuildContext context) {
    final nextDate = _nextCollectionDate();
    final formatted = DateFormat('EEEE, MMM d').format(nextDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [AppColors.green, AppColors.greenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 10),
            color: Colors.black.withValues(alpha: 0.10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Next Collection',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.calendar_month, color: Colors.white),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatted,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _CollectionTag(
                  label: 'Biodegradable', color: AppColors.biodegradable),
              _CollectionTag(label: 'Recyclable', color: AppColors.recyclable),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollectionTag extends StatelessWidget {
  const _CollectionTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _CleanlinessCard extends StatelessWidget {
  const _CleanlinessCard();

  @override
  Widget build(BuildContext context) {
    const percent = 0.87;
    return EcoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Community Cleanliness',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    value: percent,
                    minHeight: 10,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation(AppColors.green),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                '87%',
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Excellent! Keep up the great work',
            style: TextStyle(color: AppColors.subtext),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.bg,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color bg;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration:
                BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
