import 'package:ecocollect/app/router/app_routes.dart';
import 'package:ecocollect/app/theme/app_colors.dart';
import 'package:ecocollect/app/widgets/eco_card.dart';
import 'package:ecocollect/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/settings_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final smsNumber = TextEditingController();
  final nameController = TextEditingController();
  bool saved = false;

  @override
  void dispose() {
    smsNumber.dispose();
    nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final settings = ref.read(settingsProvider);
    final newSms = smsNumber.text.trim();
    final hasSmsChanged = settings.loaded && newSms != settings.smsNumber;

    if (!mounted) return;

    if (!hasSmsChanged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing to save')), 
      );
      return;
    }

    setState(() => saved = true);

    await ref.read(settingsProvider.notifier).setSmsNumber(newSms);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved.')));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => saved = false);
  }

  void _showEditNameDialog() {
    final auth = ref.read(authProvider);
    nameController.text = auth.username ?? '';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Enter your name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                final navigator = Navigator.of(context);
                await ref.read(authProvider.notifier).updateUsername(newName);
                if (!mounted) return;
                navigator.pop();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (!mounted) return;
              router.go(AppRoutes.login);
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final authState = ref.watch(authProvider);

    // Keep the SMS field in sync when settings are updated externally.
    if (settings.loaded && smsNumber.text.trim() != settings.smsNumber.trim()) {
      smsNumber.text = settings.smsNumber;
    }

    final hasSmsChanged = settings.loaded && smsNumber.text.trim() != settings.smsNumber.trim();
    final canSave = !saved;

    final memberSince = DateTime.now().year;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: _ProfileHeader(
              username: authState.username,
              role: authState.role,
              memberSince: memberSince,
              onEditName: _showEditNameDialog,
              onLogout: _logout,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 12),
                _ToggleTile(
                  icon: Icons.notifications_none,
                  title: 'Push Notifications',
                  subtitle: 'Get app notifications',
                  value: settings.pushNotifications,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setPush(v),
                ),
                const SizedBox(height: 12),
                _ToggleTile(
                  icon: Icons.chat_bubble_outline,
                  title: 'SMS Reminders',
                  subtitle: 'Text message alerts',
                  value: settings.smsReminders,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setSmsReminders(v),
                ),
                const SizedBox(height: 12),
                _ToggleTile(
                  icon: Icons.cloud_outlined,
                  title: 'Offline Sync',
                  subtitle: 'Auto-sync when online',
                  value: settings.offlineSync,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setOfflineSync(v),
                ),
                const SizedBox(height: 18),
                const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 12),
                EcoCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('SMS Number', style: TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: smsNumber,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_android)),
                        onChanged: (_) {
                          // Rebuild to update the save button state.
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'This number will receive SMS notifications and reminders',
                        style: TextStyle(color: AppColors.subtext, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Offline (Demo)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 12),
                _ToggleTile(
                  icon: Icons.cloud_off,
                  title: 'Offline Mode Banner',
                  subtitle: 'Simulate no internet for prototype flows',
                  value: settings.demoSimulateOffline,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setDemoSimulateOffline(v),
                ),
                const SizedBox(height: 18),
                const Text('Your Impact', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Row(
                      children: [
                        Expanded(child: _ImpactCard(value: '47', label: 'Reports Filed', color: AppColors.green)),
                        SizedBox(width: isWide ? 16 : 12),
                        Expanded(child: _ImpactCard(value: '156', label: 'Collections', color: AppColors.recyclable)),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Row(
                      children: [
                        Expanded(child: _ImpactCard(value: '1,250', label: 'Total Points', color: Color(0xFFF59E0B))),
                        SizedBox(width: isWide ? 16 : 12),
                        Expanded(child: _ImpactCard(value: '5', label: 'Badges Earned', color: Color(0xFF7C3AED))),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: canSave ? _save : null,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                    child: Text(
                      saved ? 'Saving...' : (hasSmsChanged ? 'Save changes' : 'Save settings'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.username,
    required this.role,
    required this.memberSince,
    required this.onEditName,
    required this.onLogout,
  });

  final String? username;
  final String? role;
  final int memberSince;
  final VoidCallback onEditName;
  final VoidCallback onLogout;

  String get _initials {
    final name = username?.trim();
    if (name == null || name.isEmpty) return 'GU';
    final parts = name.split(' ');
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.green, AppColors.greenDark],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Profile & Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  )),
              IconButton(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, color: Colors.white),
                tooltip: 'Logout',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onEditName,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white.withValues(alpha: 0.30),
                      child: Text(
                        _initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.edit, size: 16, color: AppColors.green),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username ?? 'Guest User',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role ?? 'Visitor',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Member since $memberSince',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onEditName,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white24,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                child: const Text('Edit', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.subtext)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.green,
            activeTrackColor: AppColors.green.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 28, color: color),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: AppColors.subtext)),
        ],
      ),
    );
  }
}
