// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../features/students/presentation/pages/students_page.dart';
import '../../features/teachers/presentation/pages/teachers_page.dart';
import '../../features/batches/presentation/pages/batches_page.dart';
import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/payments/presentation/pages/payments_page.dart';
import '../../features/materials/presentation/pages/materials_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/placeholder_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) async {
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: AppConstants.accessTokenKey);
      final isAuth = token != null && token.isNotEmpty;
      final loc = state.matchedLocation;

      final publicRoutes = ['/login', '/signup', '/join',
          '/forgot-password', '/reset-password'];
      final isPublic = publicRoutes.any((p) => loc.startsWith(p));
      final isSplash = loc == '/splash';

      if (isSplash) return null;
      if (!isAuth && !isPublic) return '/login';
      if (isAuth && isPublic) return '/dashboard';
      return null;
    },
    routes: [
      // ── Public ──────────────────────────────────────────────────────────
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login',  builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/signup',
        builder: (_, state) =>
            SignupPage(referralCode: state.uri.queryParameters['ref']),
      ),
      GoRoute(path: '/join',
          builder: (_, __) => const PlaceholderPage(
              title: 'Join with Branch Code', icon: Icons.group_add_outlined)),
      GoRoute(path: '/forgot-password',
          builder: (_, __) => const PlaceholderPage(
              title: 'Forgot Password', icon: Icons.lock_reset_outlined)),
      GoRoute(path: '/reset-password',
          builder: (_, __) => const PlaceholderPage(
              title: 'Reset Password', icon: Icons.lock_outline)),

      // ── Authenticated shell ──────────────────────────────────────────────
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(child: child, location: state.matchedLocation),
        routes: [
          GoRoute(path: '/dashboard',
              builder: (_, __) => const AdminDashboardPage()),

          // Students
          GoRoute(path: '/students',
              builder: (_, __) => const StudentsPage()),
          GoRoute(path: '/students/add',
              builder: (_, __) => const PlaceholderPage(
                  title: 'Add Student', icon: Icons.person_add_outlined)),
          GoRoute(path: '/students/:id',
              builder: (_, s) => PlaceholderPage(
                  title: 'Student: ${s.pathParameters['id']}',
                  icon: Icons.person_outline)),

          // Teachers
          GoRoute(path: '/teachers',
              builder: (_, __) => const TeachersPage()),
          GoRoute(path: '/teachers/add',
              builder: (_, __) => const PlaceholderPage(
                  title: 'Add Teacher', icon: Icons.person_add_outlined)),

          // Batches
          GoRoute(path: '/batches',
              builder: (_, __) => const BatchesPage()),

          // Attendance
          GoRoute(path: '/attendance',
              builder: (_, __) => const AttendancePage()),
          GoRoute(path: '/attendance/mark',
              builder: (_, __) => const PlaceholderPage(
                  title: 'Mark Attendance', icon: Icons.how_to_reg_outlined)),

          // Payments
          GoRoute(path: '/payments',
              builder: (_, __) => const PaymentsPage()),
          GoRoute(path: '/payments/record',
              builder: (_, __) => const PlaceholderPage(
                  title: 'Record Payment', icon: Icons.add_card_outlined)),

          // Materials
          GoRoute(path: '/materials',
              builder: (_, __) => const MaterialsPage()),
          GoRoute(path: '/materials/upload',
              builder: (_, __) => const PlaceholderPage(
                  title: 'Upload Material', icon: Icons.upload_file_outlined)),

          // Analytics
          GoRoute(path: '/analytics',
              builder: (_, __) => const AnalyticsPage()),

          // Notifications
          GoRoute(path: '/notifications',
              builder: (_, __) => const NotificationsPage()),

          // Subscription
          GoRoute(path: '/subscription',
              builder: (_, __) => const SubscriptionPage()),

          // Profile & Settings
          GoRoute(path: '/profile',
              builder: (_, __) => const ProfilePage()),
          GoRoute(path: '/settings',
              builder: (_, __) => const SettingsPage()),
          GoRoute(path: '/more',
              builder: (_, __) => const PlaceholderPage(
                  title: 'More', icon: Icons.more_horiz)),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
          const SizedBox(height: 16),
          const Text('Page not found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(state.error.toString(),
              style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => state.namedLocation('/dashboard'),
            child: const Text('Go Home')),
        ]),
      ),
    ),
  );
});
