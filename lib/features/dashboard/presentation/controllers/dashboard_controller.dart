// lib/features/dashboard/presentation/controllers/dashboard_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/rbac/app_roles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

// ── Models ────────────────────────────────────────────────────────────────────
class DashboardData {
  final int studentCount;
  final int teacherCount;
  final int batchCount;
  final int attendancePct;
  final int monthlyRevenue;
  final int dueFees;
  final String planName;
  final bool isFree;
  final bool isTrial;
  final int trialDaysLeft;
  final int studentLimit;
  final bool isNearLimit;
  final List<ActivityItem> recentActivities;

  const DashboardData({
    required this.studentCount,  required this.teacherCount,
    required this.batchCount,    required this.attendancePct,
    required this.monthlyRevenue,required this.dueFees,
    required this.planName,      required this.isFree,
    required this.isTrial,       required this.trialDaysLeft,
    required this.studentLimit,  required this.isNearLimit,
    required this.recentActivities,
  });

  factory DashboardData.fromApi(Map<String, dynamic> json) {
    final count = json['student_count'] ?? 0;
    final sub   = json['subscription']  ?? {};
    final plan  = sub['plan']           ?? {};
    final limit = plan['student_limit'] ?? 999999;
    return DashboardData(
      studentCount:   count,
      teacherCount:   json['teacher_count']   ?? 0,
      batchCount:     json['batch_count']     ?? 0,
      attendancePct:  json['attendance_pct']  ?? 0,
      monthlyRevenue: json['monthly_revenue'] ?? 0,
      dueFees:        json['due_fees']        ?? 0,
      planName:       plan['name']            ?? 'Free',
      isFree:         (plan['code'] ?? 'FREE') == 'FREE',
      isTrial:        sub['status'] == 'TRIAL',
      trialDaysLeft:  sub['days_remaining']   ?? 0,
      studentLimit:   limit,
      isNearLimit:    limit < 999999 && (count / limit) > 0.85,
      recentActivities: (json['recent_activities'] as List? ?? [])
          .map((a) => ActivityItem.fromJson(a)).toList(),
    );
  }
}

class ActivityItem {
  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final Color color;

  const ActivityItem({
    required this.title, required this.subtitle, required this.timeAgo,
    required this.icon,  required this.color,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> j) => ActivityItem(
    title:    j['title']    ?? '',
    subtitle: j['subtitle'] ?? '',
    timeAgo:  j['time_ago'] ?? '',
    icon:  _icon(j['type'] ?? ''),
    color: _color(j['type'] ?? ''),
  );

  static IconData _icon(String t) {
    switch (t) {
      case 'student':    return Icons.person_add;
      case 'payment':    return Icons.payment;
      case 'attendance': return Icons.fact_check;
      case 'material':   return Icons.upload_file;
      default:           return Icons.info_outline;
    }
  }

  static Color _color(String t) {
    switch (t) {
      case 'student':    return AppColors.primary;
      case 'payment':    return AppColors.success;
      case 'attendance': return AppColors.accent;
      case 'material':   return const Color(0xFF7C3AED);
      default:           return AppColors.textSecondary;
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// Current role — reads from secure storage (falls back to orgOwner in mock mode)
final currentRoleProvider = FutureProvider<AppRole>((ref) async {
  const storage = FlutterSecureStorage();
  final role = await storage.read(key: AppConstants.kUserRole) ?? 'ORG_OWNER';
  return AppRole.fromString(role);
});

/// Sync wrapper used by UI widgets that need AppRole directly
final currentRoleSync = Provider<AppRole>((ref) {
  final async = ref.watch(currentRoleProvider);
  return async.when(
    data: (r) => r,
    loading: () => AppRole.orgOwner,
    error: (_, __) => AppRole.orgOwner,
  );
});

final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  if (AppConstants.useMockData) {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockDashboard.data;
  }
  final client = ref.read(apiClientProvider);
  final res = await client.get(ApiEndpoints.adminDashboard);
  return DashboardData.fromApi(res.data ?? {});
});
