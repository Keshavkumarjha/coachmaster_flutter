// lib/features/settings/presentation/pages/settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _Section('Account', [
            _Tile(Icons.person_outline, 'My Profile', onTap: () => context.push('/profile')),
            _Tile(Icons.lock_outline, 'Change Password', onTap: () {}),
            _Tile(Icons.notifications_outlined, 'Notification Preferences', onTap: () {}),
          ]),
          _Section('Institute', [
            _Tile(Icons.business_outlined, 'Institute Settings', onTap: () {}),
            _Tile(Icons.location_city_outlined, 'Branch Management', onTap: () {}),
            _Tile(Icons.people_outlined, 'Manage Roles & Access', onTap: () {}),
          ]),
          _Section('Subscription', [
            _Tile(Icons.card_membership_outlined, 'Plans & Billing',
                onTap: () => context.push('/subscription'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: const Text('Growth',
                      style: TextStyle(color: AppColors.primary,
                          fontSize: 11, fontWeight: FontWeight.w700)),
                )),
            _Tile(Icons.receipt_long_outlined, 'Invoices & History', onTap: () {}),
            _Tile(Icons.redeem_outlined, 'Referral Program', onTap: () => context.push('/subscription')),
          ]),
          _Section('App', [
            _Tile(Icons.palette_outlined, 'Appearance', onTap: () {},
                trailing: const Text('System', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
            _Tile(Icons.language_outlined, 'Language', onTap: () {},
                trailing: const Text('English', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))),
            _Tile(Icons.info_outline, 'About CoachMaster', onTap: () => _showAbout(context)),
          ]),
          _Section('', [
            _Tile(Icons.logout_rounded, 'Sign Out',
                color: AppColors.danger,
                onTap: () => _confirmLogout(context, ref)),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CoachMaster',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.school_rounded, color: Colors.white, size: 26),
      ),
      children: const [
        SizedBox(height: 8),
        Text('Multi-tenant Coaching Institute Management Platform.\n\nManage students, attendance, fees, materials and more.'),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(title.toUpperCase(),
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  color: AppColors.textHint, letterSpacing: 0.8)),
        ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: List.generate(children.length, (i) => Column(children: [
            children[i],
            if (i < children.length - 1)
              const Divider(height: 1, indent: 52),
          ])),
        ),
      ),
    ],
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? color;
  const _Tile(this.icon, this.label, {this.onTap, this.trailing, this.color});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
    title: Text(label,
        style: TextStyle(fontSize: 14, color: color ?? AppColors.textPrimary, fontWeight: FontWeight.w500)),
    trailing: trailing ??
        (onTap != null ? const Icon(Icons.chevron_right, size: 18, color: AppColors.textHint) : null),
    onTap: onTap,
    dense: true,
  );
}
