// lib/core/rbac/app_roles.dart
// ─── RBAC System ─────────────────────────────────────────────────────────────

enum AppRole {
  superAdmin,
  orgOwner,
  orgAdmin,
  branchAdmin,
  staff,
  teacher,
  student,
  parent,
  dedicatedUser;

  static AppRole fromString(String role) {
    switch (role.toUpperCase()) {
      case 'ORG_OWNER':    return AppRole.orgOwner;
      case 'ORG_ADMIN':    return AppRole.orgAdmin;
      case 'BRANCH_ADMIN': return AppRole.branchAdmin;
      case 'STAFF':        return AppRole.staff;
      case 'TEACHER':      return AppRole.teacher;
      case 'STUDENT':      return AppRole.student;
      case 'PARENT':       return AppRole.parent;
      default:             return AppRole.student;
    }
  }

  String get displayName {
    switch (this) {
      case AppRole.superAdmin:    return 'Super Admin';
      case AppRole.orgOwner:      return 'Institute Owner';
      case AppRole.orgAdmin:      return 'Admin';
      case AppRole.branchAdmin:   return 'Branch Admin';
      case AppRole.staff:         return 'Staff';
      case AppRole.teacher:       return 'Teacher';
      case AppRole.student:       return 'Student';
      case AppRole.parent:        return 'Parent';
      case AppRole.dedicatedUser: return 'Custom Role';
    }
  }
}

class Permission {
  Permission._();
  // Students
  static const String viewStudents    = 'view_students';
  static const String createStudent   = 'create_student';
  static const String editStudent     = 'edit_student';
  static const String deleteStudent   = 'delete_student';
  // Teachers
  static const String viewTeachers    = 'view_teachers';
  static const String createTeacher   = 'create_teacher';
  // Attendance
  static const String markAttendance  = 'mark_attendance';
  static const String viewAttendance  = 'view_attendance';
  // Payments
  static const String viewPayments    = 'view_payments';
  static const String managePayments  = 'manage_payments';
  // Analytics
  static const String viewAnalytics   = 'view_analytics';
  static const String viewRevenue     = 'view_revenue';
  // Materials
  static const String uploadMaterials = 'upload_materials';
  static const String viewMaterials   = 'view_materials';
  // Batches
  static const String manageBatches   = 'manage_batches';
  // Settings
  static const String manageSettings  = 'manage_settings';
  static const String manageSubscription = 'manage_subscription';
  // Org-level
  static const String viewAllOrgs     = 'view_all_orgs';
}

class RolePermissions {
  static const Map<AppRole, Set<String>> _map = {
    AppRole.superAdmin: {
      Permission.viewAllOrgs,Permission.viewRevenue,Permission.viewAnalytics,
      Permission.manageSettings,Permission.manageSubscription,
    },
    AppRole.orgOwner: {
      Permission.viewStudents,Permission.createStudent,Permission.editStudent,Permission.deleteStudent,
      Permission.viewTeachers,Permission.createTeacher,
      Permission.markAttendance,Permission.viewAttendance,
      Permission.viewPayments,Permission.managePayments,
      Permission.viewAnalytics,Permission.viewRevenue,
      Permission.uploadMaterials,Permission.viewMaterials,
      Permission.manageBatches,Permission.manageSettings,Permission.manageSubscription,
    },
    AppRole.orgAdmin: {
      Permission.viewStudents,Permission.createStudent,Permission.editStudent,Permission.deleteStudent,
      Permission.viewTeachers,Permission.createTeacher,
      Permission.markAttendance,Permission.viewAttendance,
      Permission.viewPayments,Permission.managePayments,
      Permission.viewAnalytics,Permission.viewRevenue,
      Permission.uploadMaterials,Permission.viewMaterials,
      Permission.manageBatches,Permission.manageSettings,Permission.manageSubscription,
    },
    AppRole.branchAdmin: {
      Permission.viewStudents,Permission.createStudent,Permission.editStudent,
      Permission.viewTeachers,Permission.createTeacher,
      Permission.markAttendance,Permission.viewAttendance,
      Permission.viewPayments,Permission.managePayments,
      Permission.viewAnalytics,Permission.uploadMaterials,Permission.viewMaterials,
      Permission.manageBatches,
    },
    AppRole.staff: {
      Permission.viewStudents,Permission.editStudent,
      Permission.markAttendance,Permission.viewAttendance,
      Permission.manageBatches,Permission.viewMaterials,
    },
    AppRole.teacher: {
      Permission.viewStudents,Permission.markAttendance,Permission.viewAttendance,
      Permission.uploadMaterials,Permission.viewMaterials,
    },
    AppRole.student: {
      Permission.viewAttendance,Permission.viewMaterials,Permission.viewPayments,
    },
    AppRole.parent: {
      Permission.viewAttendance,Permission.viewMaterials,Permission.viewPayments,
    },
    AppRole.dedicatedUser: {
      // Configurable - starts with basic
      Permission.viewStudents,Permission.viewAttendance,
    },
  };

  static bool hasPermission(AppRole role, String permission) {
    return _map[role]?.contains(permission) ?? false;
  }

  static Set<String> permissionsFor(AppRole role) => _map[role] ?? {};
}
