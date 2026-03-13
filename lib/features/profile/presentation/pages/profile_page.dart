// lib/features/profile/presentation/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/rbac/app_roles.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleSync);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('My Profile'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Edit')),
        ],
      ),
      body: FutureBuilder<Map<String, String?>>(
        future: _loadProfile(),
        builder: (context, snap) {
          final data = snap.data ?? {};
          final name   = data['name'] ?? 'Demo Admin';
          final mobile = data['mobile'] ?? '';
          final org    = data['org'] ?? 'Brilliant Minds Academy';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              // Avatar card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withOpacity(0.12),
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800,
                          color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  _RoleBadge(role),
                  if (mobile.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(mobile,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.business_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(org,
                          style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    ]),
                  ),
                ]),
              ),

              const SizedBox(height: 16),

              // Info tiles
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(children: [
                  _InfoTile('Role', role.displayName, Icons.badge_outlined),
                  const Divider(height: 1, indent: 52),
                  _InfoTile('Mobile', mobile.isEmpty ? 'Not set' : mobile, Icons.phone_outlined),
                  const Divider(height: 1, indent: 52),
                  _InfoTile('Institute', org, Icons.business_outlined),
                ]),
              ),

              const SizedBox(height: 16),

              // Permissions chip list
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Permissions',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: RolePermissions.permissionsFor(role)
                        .map((p) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                          ),
                          child: Text(p.replaceAll('_', ' '),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.primary,
                                  fontWeight: FontWeight.w500)),
                        ))
                        .toList(),
                  ),
                ]),
              ),
              const SizedBox(height: 40),
            ]),
          );
        },
      ),
    );
  }

  Future<Map<String, String?>> _loadProfile() async {
    const s = FlutterSecureStorage();
    return {
      'name':   await s.read(key: AppConstants.kUserName),
      'mobile': await s.read(key: AppConstants.kUserMobile),
      'org':    await s.read(key: AppConstants.kOrgName),
    };
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }
}

class _RoleBadge extends StatelessWidget {
  final AppRole role;
  const _RoleBadge(this.role);
  @override
  Widget build(BuildContext context) {
    const colors = {
      AppRole.orgOwner:    Color(0xFF4F46E5),
      AppRole.orgAdmin:    Color(0xFF4F46E5),
      AppRole.branchAdmin: Color(0xFF0891B2),
      AppRole.teacher:     Color(0xFF059669),
      AppRole.staff:       Color(0xFF7C3AED),
      AppRole.student:     Color(0xFF10B981),
      AppRole.parent:      Color(0xFFD97706),
    };
    final c = colors[role] ?? const Color(0xFF64748B);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.withOpacity(0.3)),
      ),
      child: Text(role.displayName,
          style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _InfoTile(this.label, this.value, this.icon);
  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: Icon(icon, size: 18, color: AppColors.textSecondary),
    title: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
    subtitle: Text(value,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500,
            color: AppColors.textPrimary)),
  );
}
