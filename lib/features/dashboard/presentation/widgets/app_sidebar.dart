// lib/features/dashboard/presentation/widgets/app_sidebar.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/rbac/app_roles.dart';

class AppSidebar extends StatelessWidget {
  final bool collapsed;
  final AppRole role;
  final String currentPath;
  const AppSidebar({super.key,required this.collapsed,required this.role,required this.currentPath});

  @override
  Widget build(BuildContext context) {
    final items = _menuItems(role);
    final w = collapsed ? 72.0 : 240.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: w,
      decoration: const BoxDecoration(
        color: AppColors.sidebarBg,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: Column(children: [
        // Brand
        Container(
          height: 64,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 16),
          alignment: collapsed ? Alignment.center : Alignment.centerLeft,
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white12))),
          child: Row(mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent]), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
            ),
            if (!collapsed) ...[
              const SizedBox(width: 10),
              const Text('CoachMaster', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ]),
        ),
        // Menu items
        Expanded(
          child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
            ...items.map((item) => _SidebarItem(item: item, collapsed: collapsed, currentPath: currentPath)),
          ]),
        ),
        // Bottom: Settings + Subscription
        Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white12))),
          child: Column(children: [
            _SidebarItem(item: _MenuItem('Subscription', Icons.card_membership_outlined, '/subscription'), collapsed: collapsed, currentPath: currentPath),
            _SidebarItem(item: _MenuItem('Settings', Icons.settings_outlined, '/settings'), collapsed: collapsed, currentPath: currentPath),
            _SidebarItem(item: _MenuItem('Profile', Icons.person_outline, '/profile'), collapsed: collapsed, currentPath: currentPath),
          ]),
        ),
      ]),
    );
  }

  List<_MenuItem> _menuItems(AppRole role) {
    final items = <_MenuItem>[
      _MenuItem('Dashboard', Icons.dashboard_outlined, '/dashboard'),
    ];
    if (RolePermissions.hasPermission(role, Permission.viewStudents)) items.add(_MenuItem('Students', Icons.people_outline, '/students'));
    if (RolePermissions.hasPermission(role, Permission.viewTeachers)) items.add(_MenuItem('Teachers', Icons.school_outlined, '/teachers'));
    if (RolePermissions.hasPermission(role, Permission.manageBatches)) items.add(_MenuItem('Batches', Icons.class_outlined, '/batches'));
    if (RolePermissions.hasPermission(role, Permission.viewAttendance)) items.add(_MenuItem('Attendance', Icons.fact_check_outlined, '/attendance'));
    if (RolePermissions.hasPermission(role, Permission.viewMaterials)) items.add(_MenuItem('Materials', Icons.folder_outlined, '/materials'));
    if (RolePermissions.hasPermission(role, Permission.viewPayments)) items.add(_MenuItem('Payments', Icons.payment_outlined, '/payments'));
    if (RolePermissions.hasPermission(role, Permission.viewAnalytics)) items.add(_MenuItem('Analytics', Icons.bar_chart_outlined, '/analytics'));
    items.add(_MenuItem('Notifications', Icons.notifications_outlined, '/notifications'));
    return items;
  }
}

class _MenuItem {
  final String label;
  final IconData icon;
  final String route;
  const _MenuItem(this.label, this.icon, this.route);
}

class _SidebarItem extends StatelessWidget {
  final _MenuItem item;
  final bool collapsed;
  final String currentPath;
  const _SidebarItem({required this.item,required this.collapsed,required this.currentPath});

  @override
  Widget build(BuildContext context) {
    final active = currentPath.startsWith(item.route);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: active ? AppColors.sidebarActive.withOpacity(0.3) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: active ? AppColors.sidebarActive : Colors.transparent),
      ),
      child: ListTile(
        dense: true,
        onTap: () => context.go(item.route),
        leading: Icon(item.icon, color: active ? Colors.white : AppColors.sidebarItem, size: 20),
        title: collapsed ? null : Text(item.label, style: TextStyle(color: active ? Colors.white : AppColors.sidebarItem, fontWeight: active ? FontWeight.w600 : FontWeight.w400, fontSize: 14)),
        contentPadding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 8, vertical: 0),
        horizontalTitleGap: 8,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
