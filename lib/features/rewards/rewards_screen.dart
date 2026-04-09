import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/rewards_provider.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  Future<void> _redeem(String item, int cost) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm redemption'),
        content: Text('Redeem $item for $cost points?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final success = await ref.read(rewardsProvider.notifier).tryRedeem(cost);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Redeemed successfully!' : 'Not enough points.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    final points = ref.watch(rewardsProvider).points;
    final progress = (points / 2000).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rewards & Points', style: titleStyle),
          const SizedBox(height: 6),
          const Text('Earn points, make a difference', style: TextStyle(color: AppColors.subtext)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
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
                const Text('Your Points', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  '$points',
                  style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Progress to next level', style: TextStyle(color: Colors.white)),
                    ),
                    const Text('2000 pts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    const Icon(Icons.emoji_events, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Your Badges', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              return Row(
                children: [
                  Expanded(child: _Badge(label: 'Eco Hero', icon: Icons.star)),
                  SizedBox(width: isWide ? 16 : 10),
                  Expanded(child: _Badge(label: 'Recycling\nChampion', icon: Icons.recycling)),
                  SizedBox(width: isWide ? 16 : 10),
                  Expanded(child: _Badge(label: 'Community\nLeader', icon: Icons.groups)),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          const _HowToEarnPointsCard(),
          const SizedBox(height: 18),
          const Text('Redeem Rewards', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 12),
          _RewardTile(
            title: 'Coffee Shop Voucher',
            cost: 500,
            icon: Icons.coffee,
            onRedeem: () => _redeem('Coffee Shop Voucher', 500),
          ),
          const SizedBox(height: 12),
          _RewardTile(
            title: 'Reusable Water Bottle',
            cost: 800,
            icon: Icons.water_drop,
            onRedeem: () => _redeem('Reusable Water Bottle', 800),
          ),
          const SizedBox(height: 12),
          _RewardTile(
            title: 'Eco Bag Set',
            cost: 600,
            icon: Icons.shopping_bag,
            onRedeem: () => _redeem('Eco Bag Set', 600),
          ),
          const SizedBox(height: 12),
          _RewardTile(
            title: 'Tree Planting Certificate',
            cost: 1000,
            icon: Icons.park,
            onRedeem: () => _redeem('Tree Planting Certificate', 1000),
          ),
          const SizedBox(height: 12),
          _RewardTile(
            title: 'Grocery Store Discount',
            cost: 750,
            icon: Icons.shopping_cart,
            onRedeem: () => _redeem('Grocery Store Discount', 750),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({
    required this.title,
    required this.cost,
    required this.icon,
    required this.onRedeem,
  });

  final String title;
  final int cost;
  final IconData icon;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 6),
                    Text('$cost points', style: const TextStyle(color: AppColors.subtext)),
                  ],
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onRedeem,
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
  }
}

class _HowToEarnPointsCard extends StatelessWidget {
  const _HowToEarnPointsCard();

  @override
  Widget build(BuildContext context) {
    const titleColor = AppColors.recyclable;
    const surface = Color(0xFFEFF6FF);
    const border = Color(0xFFBFD9FF);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                Icon(Icons.trending_up, color: titleColor),
                SizedBox(width: 10),
                Text(
                  'How to Earn Points',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: titleColor),
                ),
              ],
            ),
            SizedBox(height: 10),
            _BulletLine(text: 'Report illegal dumping: +100 pts'),
            SizedBox(height: 8),
            _BulletLine(text: 'Proper waste segregation: +50 pts'),
            SizedBox(height: 8),
            _BulletLine(text: 'Weekly collection participation: +25 pts'),
            SizedBox(height: 8),
            _BulletLine(text: 'Refer a neighbor: +150 pts'),
          ],
        ),
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Text('•', style: TextStyle(color: AppColors.recyclable, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.recyclable, height: 1.25),
          ),
        ),
      ],
    );
  }
}

