// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // ─── API ──────────────────────────────────────────────────────────────────
  /// Change this to your actual backend URL for production.
  /// Set useMockData = true to run with demo data (no backend needed).
  static const String baseUrl = 'http://localhost:8000/api';
  static const bool useMockData = true; // ← flip to false when backend is ready

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
  static const int pageSize = 20;

  // ─── Secure storage keys ──────────────────────────────────────────────────
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String kOrgPublicId = 'org_public_id';
  static const String kUserMobile = 'user_mobile';
  static const String kUserRole = 'user_role';
  static const String kBranchId = 'branch_id';
  static const String kUserId = 'user_id';
  static const String kOrgName = 'org_name';
  static const String kUserName = 'user_name';

  // Aliases
  static const String selectedOrgIdKey = kOrgPublicId;
  static const String refreshTokenKey_ = refreshTokenKey;
}

class ApiEndpoints {
  ApiEndpoints._();
  static const String login = '/auth/login/';
  static const String orgSignup = '/auth/org-signup/';
  static const String branchJoin = '/auth/branch-join/';
  static const String forgotPassword = '/auth/forgot-password/';
  static const String resetPassword = '/auth/reset-password/';
  static const String tokenRefresh = '/auth/token/refresh/';
  static const String orgMe = '/org/me/';
  static const String adminDashboard = '/dashboard/';
  static const String studentDashboard = '/student-dashboard/';
  static const String subscription = '/subscription/';
  static const String subscriptionPlans = '/subscription/plans/';
  static const String subscriptionUsage = '/subscription/usage/';
  static const String subscriptionUpgrade = '/subscription/subscribe/';
  static const String credits = '/wallet/';
  static const String referral = '/referral/';
  static const String welcomeBonus = '/wallet/activate-welcome/';
  static const String students = '/students/';
  static const String teachers = '/teachers/';
  static const String batches = '/batches/';
  static const String attendance = '/attendance/';
  static const String invoices = '/invoices/';
  static const String transactions = '/transactions/';
  static const String announcements = '/announcements/';
}
