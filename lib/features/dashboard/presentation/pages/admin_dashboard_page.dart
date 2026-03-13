// lib/features/dashboard/presentation/pages/admin_dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/rbac/app_roles.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../controllers/dashboard_controller.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardDataProvider);
    final role  = ref.watch(currentRoleSync);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(dashboardDataProvider.future),
        child: CustomScrollView(
          slivers: [
            // ── App bar ───────────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: AppColors.surface,
              elevation: 0,
              scrolledUnderElevation: 1,
              titleSpacing: 20,
              title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good ${_greeting()}!',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary,
                        fontWeight: FontWeight.normal)),
                Text(role.displayName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
              ]),
              actions: [
                state.when(
                  data: (d) => _PlanBadge(planName: d.planName, isFree: d.isFree),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                  onPressed: () => context.push('/notifications'),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.primary.withOpacity(0.12),
                      child: const Icon(Icons.person, color: AppColors.primary, size: 18),
                    ),
                  ),
                ),
              ],
            ),

            // ── Body ──────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: state.when(
                loading: () => const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator())),
                error: (e, _) => SliverFillRemaining(
                    child: _ErrorView(e.toString(), onRetry: () => ref.refresh(dashboardDataProvider))),
                data: (data) => SliverList(
                  delegate: SliverChildListDelegate([
                    // Banners
                    if (data.isTrial) _TrialBanner(daysLeft: data.trialDaysLeft),
                    if (data.isNearLimit)
                      _LimitBanner(count: data.studentCount, limit: data.studentLimit),

                    // Stats
                    _StatsGrid(data: data, role: role),
                    const SizedBox(height: 24),

                    // Quick actions
                    _SectionHeader('Quick Actions'),
                    const SizedBox(height: 12),
                    _QuickActions(role: role),
                    const SizedBox(height: 24),

                    // Overview chart placeholder
                    if (RolePermissions.hasPermission(role, Permission.viewRevenue)) ...[
                      _SectionHeader('This Month'),
                      const SizedBox(height: 12),
                      _MonthlyOverview(data: data),
                      const SizedBox(height: 24),
                    ],

                    // Recent activity
                    _SectionHeader('Recent Activity'),
                    const SizedBox(height: 12),
                    _RecentActivity(activities: data.recentActivities),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }
}

// ── Plan badge ────────────────────────────────────────────────────────────────
class _PlanBadge extends StatelessWidget {
  final String planName;
  final bool isFree;
  const _PlanBadge({required this.planName, required this.isFree});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.push('/subscription'),
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: (isFree ? AppColors.success : AppColors.primary).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isFree ? AppColors.success : AppColors.primary, width: 1.2),
      ),
      child: Text(planName,
          style: TextStyle(
              color: isFree ? AppColors.success : AppColors.primary,
              fontSize: 11, fontWeight: FontWeight.w700)),
    ),
  );
}

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(
          fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary));
}

// ── Stats grid ────────────────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final DashboardData data;
  final AppRole role;
  const _StatsGrid({required this.data, required this.role});

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      StatCard(label: 'Students', value: '${data.studentCount}',
          icon: Icons.people_rounded, color: AppColors.primary,
          onTap: () => context.push('/students')),
      StatCard(label: 'Teachers', value: '${data.teacherCount}',
          icon: Icons.school_rounded, color: AppColors.accent,
          onTap: () => context.push('/teachers')),
      StatCard(label: 'Batches', value: '${data.batchCount}',
          icon: Icons.class_rounded, color: AppColors.warning,
          onTap: () => context.push('/batches')),
      StatCard(label: "Today's Att.", value: '${data.attendancePct}%',
          icon: Icons.check_circle_rounded, color: AppColors.success,
          onTap: () => context.push('/attendance')),
      if (RolePermissions.hasPermission(role, Permission.viewRevenue)) ...[
        StatCard(label: 'Revenue', value: '₹${data.monthlyRevenue}',
            icon: Icons.currency_rupee_rounded, color: const Color(0xFF7C3AED),
            onTap: () => context.push('/payments')),
        StatCard(label: 'Due Fees', value: '₹${data.dueFees}',
            icon: Icons.pending_actions_rounded, color: AppColors.danger,
            onTap: () => context.push('/payments')),
      ],
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.4,
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) => cards[i],
    );
  }
}

// ── Banners ───────────────────────────────────────────────────────────────────
class _TrialBanner extends StatelessWidget {
  final int daysLeft;
  const _TrialBanner({required this.daysLeft});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text('Trial: $daysLeft days left',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
      TextButton(
        style: TextButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => context.push('/subscription'),
        child: const Text('Upgrade', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    ]),
  );
}

class _LimitBanner extends StatelessWidget {
  final int count;
  final int limit;
  const _LimitBanner({required this.count, required this.limit});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.warning.withOpacity(0.1),
      border: Border.all(color: AppColors.warning.withOpacity(0.5)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text('$count/$limit students — approaching plan limit',
          style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w500, fontSize: 13))),
      TextButton(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.warning,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => context.push('/subscription'),
        child: const Text('Upgrade', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    ]),
  );
}

// ── Quick actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final AppRole role;
  const _QuickActions({required this.role});

  @override
  Widget build(BuildContext context) {
    final items = <_QAItem>[
      if (RolePermissions.hasPermission(role, Permission.createStudent))
        const _QAItem('Add Student', Icons.person_add_outlined, '/students/add', AppColors.primary),
      if (RolePermissions.hasPermission(role, Permission.markAttendance))
        const _QAItem('Attendance', Icons.fact_check_outlined, '/attendance/mark', AppColors.success),
      if (RolePermissions.hasPermission(role, Permission.uploadMaterials))
        const _QAItem('Upload', Icons.upload_file_outlined, '/materials/upload', AppColors.accent),
      if (RolePermissions.hasPermission(role, Permission.managePayments))
        const _QAItem('Payment', Icons.add_card_outlined, '/payments/record', AppColors.warning),
      const _QAItem('Analytics', Icons.bar_chart_outlined, '/analytics', Color(0xFF7C3AED)),
      const _QAItem('Notifications', Icons.notifications_outlined, '/notifications', AppColors.info),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.4,
      ),
      itemCount: items.length.clamp(0, 6),
      itemBuilder: (_, i) {
        final a = items[i];
        return InkWell(
          onTap: () => context.push(a.route),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: a.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: a.color.withOpacity(0.2)),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(a.icon, color: a.color, size: 20),
              const SizedBox(height: 4),
              Text(a.label,
                  style: TextStyle(color: a.color, fontSize: 11, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
            ]),
          ),
        );
      },
    );
  }
}

class _QAItem {
  final String label;
  final IconData icon;
  final String route;
  final Color color;
  const _QAItem(this.label, this.icon, this.route, this.color);
}

// ── Monthly overview ──────────────────────────────────────────────────────────
class _MonthlyOverview extends StatelessWidget {
  final DashboardData data;
  const _MonthlyOverview({required this.data});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(children: [
      Expanded(child: _MetricTile('Revenue', '₹${data.monthlyRevenue}',
          Icons.trending_up_rounded, AppColors.success)),
      Container(width: 1, height: 48, color: AppColors.border),
      Expanded(child: _MetricTile('Due', '₹${data.dueFees}',
          Icons.pending_actions_rounded, AppColors.danger)),
      Container(width: 1, height: 48, color: AppColors.border),
      Expanded(child: _MetricTile('Attendance', '${data.attendancePct}%',
          Icons.check_circle_rounded, AppColors.primary)),
    ]),
  );
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricTile(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: color, size: 22),
    const SizedBox(height: 6),
    Text(value, style: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w800, color: color)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(
        fontSize: 11, color: AppColors.textSecondary)),
  ]);
}

// ── Recent activity ────────────────────────────────────────────────────────────
class _RecentActivity extends StatelessWidget {
  final List<ActivityItem> activities;
  const _RecentActivity({required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.timeline_outlined, size: 40, color: AppColors.textHint),
            SizedBox(height: 8),
            Text('No recent activity',
                style: TextStyle(color: AppColors.textHint, fontWeight: FontWeight.w500)),
          ]),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(activities.length, (i) {
          final item = activities[i];
          final isLast = i == activities.length - 1;
          return Column(children: [
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: item.color.withOpacity(0.12),
                child: Icon(item.icon, color: item.color, size: 16),
              ),
              title: Text(item.title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(item.subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              trailing: Text(item.timeAgo,
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
            ),
            if (!isLast)
              const Divider(height: 1, indent: 56),
          ]);
        }),
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView(this.error, {required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textHint),
        const SizedBox(height: 16),
        const Text('Could not load dashboard',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      ]),
    ),
  );
}
