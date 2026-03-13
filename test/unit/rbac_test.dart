// test/unit/rbac_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:coachmaster/core/rbac/app_roles.dart';

void main() {
  group('AppRole.fromString', () {
    test('parses ORG_OWNER correctly', () {
      expect(AppRole.fromString('ORG_OWNER'), equals(AppRole.orgOwner));
    });
    test('parses TEACHER correctly', () {
      expect(AppRole.fromString('TEACHER'), equals(AppRole.teacher));
    });
    test('falls back to student for unknown', () {
      expect(AppRole.fromString('UNKNOWN'), equals(AppRole.student));
    });
  });

  group('RolePermissions', () {
    test('orgOwner has all management permissions', () {
      expect(RolePermissions.hasPermission(AppRole.orgOwner, Permission.viewRevenue), isTrue);
      expect(RolePermissions.hasPermission(AppRole.orgOwner, Permission.manageSubscription), isTrue);
      expect(RolePermissions.hasPermission(AppRole.orgOwner, Permission.createStudent), isTrue);
      expect(RolePermissions.hasPermission(AppRole.orgOwner, Permission.markAttendance), isTrue);
    });

    test('teacher cannot manage payments', () {
      expect(RolePermissions.hasPermission(AppRole.teacher, Permission.managePayments), isFalse);
      expect(RolePermissions.hasPermission(AppRole.teacher, Permission.viewRevenue), isFalse);
    });

    test('teacher can mark attendance and upload materials', () {
      expect(RolePermissions.hasPermission(AppRole.teacher, Permission.markAttendance), isTrue);
      expect(RolePermissions.hasPermission(AppRole.teacher, Permission.uploadMaterials), isTrue);
    });

    test('student has restricted read-only permissions', () {
      expect(RolePermissions.hasPermission(AppRole.student, Permission.viewAttendance), isTrue);
      expect(RolePermissions.hasPermission(AppRole.student, Permission.createStudent), isFalse);
      expect(RolePermissions.hasPermission(AppRole.student, Permission.managePayments), isFalse);
    });

    test('parent has same permissions as student', () {
      expect(RolePermissions.hasPermission(AppRole.parent, Permission.viewAttendance), isTrue);
      expect(RolePermissions.hasPermission(AppRole.parent, Permission.viewMaterials), isTrue);
      expect(RolePermissions.hasPermission(AppRole.parent, Permission.createStudent), isFalse);
    });
  });
}
