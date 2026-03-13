// lib/shared/widgets/app_scaffold.dart
// Adaptive shell: Sidebar on wide screens, bottom nav on mobile
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/rbac/app_roles.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';

// ─── Nav item model ───────────────────────────────────────────────────────────
class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
  final List<String> allowedRoles;
  const NavItem({
    required this.label, required this.icon, required this.activeIcon,
    required this.route, required this.allowedRoles,
  });
}

const _allNavItems = [
  NavItem(label: 'Dashboard', icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded, route: '/dashboard',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','TEACHER','STAFF','STUDENT','PARENT']),
  NavItem(label: 'Students', icon: Icons.people_outline,
      activeIcon: Icons.people_rounded, route: '/students',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','STAFF','TEACHER']),
  NavItem(label: 'Teachers', icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded, route: '/teachers',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN']),
  NavItem(label: 'Batches', icon: Icons.class_outlined,
      activeIcon: Icons.class_rounded, route: '/batches',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','STAFF','TEACHER']),
  NavItem(label: 'Attendance', icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check_rounded, route: '/attendance',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','STAFF','TEACHER','STUDENT','PARENT']),
  NavItem(label: 'Payments', icon: Icons.payment_outlined,
      activeIcon: Icons.payment_rounded, route: '/payments',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','STUDENT','PARENT']),
  NavItem(label: 'Materials', icon: Icons.folder_outlined,
      activeIcon: Icons.folder_rounded, route: '/materials',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','TEACHER','STUDENT']),
  NavItem(label: 'Analytics', icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded, route: '/analytics',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN']),
  NavItem(label: 'Notifications', icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications_rounded, route: '/notifications',
      allowedRoles: ['ORG_OWNER','ORG_ADMIN','BRANCH_ADMIN','TEACHER','STAFF','STUDENT','PARENT']),
];

// ─── Shell ────────────────────────────────────────────────────────────────────
class AppShell extends ConsumerWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleSync);
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 768;
    final isTablet = width >= 768 && width < 1200;

    final visibleItems = _allNavItems
        .where((i) => i.allowedRoles.contains(role.name.toUpperCase()) ||
            i.allowedRoles.contains(_roleApiStr(role)))
        .toList();

    if (isMobile) {
      final bottomItems = visibleItems.take(4).toList();
      return Scaffold(
        body: child,
        bottomNavigationBar: _BottomNav(
            items: bottomItems, location: location),
      );
    }

    return Scaffold(
      body: Row(children: [
        _Sidebar(
            items: visibleItems, collapsed: isTablet, location: location),
        Expanded(child: child),
      ]),
    );
  }

  String _roleApiStr(AppRole role) {
    switch (role) {
      case AppRole.orgOwner:    return 'ORG_OWNER';
      case AppRole.orgAdmin:    return 'ORG_ADMIN';
      case AppRole.branchAdmin: return 'BRANCH_ADMIN';
      case AppRole.teacher:     return 'TEACHER';
      case AppRole.staff:       return 'STAFF';
      case AppRole.student:     return 'STUDENT';
      case AppRole.parent:      return 'PARENT';
      default:                  return 'STUDENT';
    }
  }
}

// ─── Sidebar ──────────────────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  final List<NavItem> items;
  final bool collapsed;
  final String location;
  const _Sidebar({required this.items, required this.collapsed, required this.location});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: collapsed ? 68.0 : 240.0,
      decoration: const BoxDecoration(
        color: AppColors.sidebarBg,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: Column(children: [
        // Brand header
        Container(
          height: 64,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 16),
          alignment: collapsed ? Alignment.center : Alignment.centerLeft,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            mainAxisAlignment:
                collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
              ),
              if (!collapsed) ...[
                const SizedBox(width: 10),
                const Text('CoachMaster',
                    style: TextStyle(
                        color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
        // Menu
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: items.map((item) =>
                _SidebarItem(item: item, collapsed: collapsed, location: location)).toList(),
          ),
        ),
        // Bottom items
        Container(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white12))),
          child: Column(children: [
            _SidebarItem(
                item: const NavItem(label: 'Subscription', icon: Icons.card_membership_outlined,
                    activeIcon: Icons.card_membership_rounded, route: '/subscription', allowedRoles: []),
                collapsed: collapsed, location: location),
            _SidebarItem(
                item: const NavItem(label: 'Settings', icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded, route: '/settings', allowedRoles: []),
                collapsed: collapsed, location: location),
          ]),
        ),
      ]),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final NavItem item;
  final bool collapsed;
  final String location;
  const _SidebarItem({required this.item, required this.collapsed, required this.location});

  @override
  Widget build(BuildContext context) {
    final active = location.startsWith(item.route);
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
        leading: Icon(
            active ? item.activeIcon : item.icon,
            color: active ? Colors.white : AppColors.sidebarItem, size: 20),
        title: collapsed
            ? null
            : Text(item.label,
                style: TextStyle(
                    color: active ? Colors.white : AppColors.sidebarItem,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 14)),
        contentPadding:
            EdgeInsets.symmetric(horizontal: collapsed ? 0 : 8, vertical: 0),
        horizontalTitleGap: 8,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

// ─── Bottom Nav ───────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final List<NavItem> items;
  final String location;
  const _BottomNav({required this.items, required this.location});

  @override
  Widget build(BuildContext context) {
    final current = items.indexWhere((i) => location.startsWith(i.route));
    final idx = current < 0 ? 0 : current;
    return BottomNavigationBar(
      currentIndex: idx,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      items: items.map((i) => BottomNavigationBarItem(
        icon: Icon(i.icon),
        activeIcon: Icon(i.activeIcon),
        label: i.label,
      )).toList(),
      onTap: (i) => context.go(items[i].route),
    );
  }
}
