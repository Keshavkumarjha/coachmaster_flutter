// lib/features/auth/data/models/auth_models.dart
// Plain Dart models — no code generation needed

class LoginRequest {
  final String mobile;
  final String password;
  const LoginRequest({required this.mobile, required this.password});
  Map<String, dynamic> toJson() => {'mobile': mobile, 'password': password};
}

class OrgSignupRequest {
  final String orgName;
  final String ownerName;
  final String ownerMobile;
  final String password;
  final String? referralCode;
  const OrgSignupRequest({
    required this.orgName, required this.ownerName,
    required this.ownerMobile, required this.password, this.referralCode,
  });
  Map<String, dynamic> toJson() => {
    'org_name': orgName, 'owner_name': ownerName,
    'mobile': ownerMobile, 'password': password,
    if (referralCode != null && referralCode!.isNotEmpty)
      'referral_code': referralCode,
  };
}

class BranchJoinRequest {
  final String publicCode;
  final String mobile;
  final String fullName;
  final String role;
  final String? password;
  const BranchJoinRequest({
    required this.publicCode, required this.mobile,
    required this.fullName, required this.role, this.password,
  });
  Map<String, dynamic> toJson() => {
    'branch_code': publicCode, 'mobile': mobile,
    'full_name': fullName, 'role': role,
    if (password != null) 'password': password,
  };
}

class BranchInfo {
  final int id;
  final String publicId;
  final String name;
  final String publicCode;
  final String city;
  final String status;
  const BranchInfo({
    required this.id, required this.publicId, required this.name,
    required this.publicCode, required this.city, required this.status,
  });
  factory BranchInfo.fromJson(Map<String, dynamic> j) => BranchInfo(
    id: j['id'] ?? 0, publicId: j['public_id'] ?? '',
    name: j['name'] ?? '', publicCode: j['public_code'] ?? '',
    city: j['city'] ?? '', status: j['status'] ?? 'ACTIVE',
  );
}

class OrganisationInfo {
  final int id;
  final String publicId;
  final String name;
  final String slug;
  final String? ownerName;
  final String? ownerMobile;
  final String status;
  const OrganisationInfo({
    required this.id, required this.publicId, required this.name,
    required this.slug, this.ownerName, this.ownerMobile, required this.status,
  });
  factory OrganisationInfo.fromJson(Map<String, dynamic> j) => OrganisationInfo(
    id: j['id'] ?? 0, publicId: j['public_id'] ?? '',
    name: j['name'] ?? '', slug: j['slug'] ?? '',
    ownerName: j['owner_name'], ownerMobile: j['owner_mobile'],
    status: j['status'] ?? 'ACTIVE',
  );
}

class MembershipInfo {
  final int id;
  final String role;
  final String status;
  final OrganisationInfo organisation;
  final BranchInfo? branch;
  const MembershipInfo({
    required this.id, required this.role, required this.status,
    required this.organisation, this.branch,
  });
  factory MembershipInfo.fromJson(Map<String, dynamic> j) => MembershipInfo(
    id: j['id'] ?? 0, role: j['role'] ?? '', status: j['status'] ?? '',
    organisation: OrganisationInfo.fromJson(j['organisation'] ?? {}),
    branch: j['branch'] != null ? BranchInfo.fromJson(j['branch']) : null,
  );
}

class UserProfile {
  final int id;
  final String mobile;
  final String? fullName;
  final String? email;
  final List<MembershipInfo> memberships;
  const UserProfile({
    required this.id, required this.mobile, this.fullName, this.email,
    this.memberships = const [],
  });
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    id: j['id'] ?? 0, mobile: j['mobile'] ?? '',
    fullName: j['full_name'], email: j['email'],
    memberships: (j['memberships'] as List? ?? [])
        .map((m) => MembershipInfo.fromJson(m)).toList(),
  );
}

class AuthResponse {
  final String access;
  final String refresh;
  final UserProfile? user;
  final List<MembershipInfo> memberships;
  final OrganisationInfo? organisation;
  const AuthResponse({
    required this.access, required this.refresh,
    this.user, this.memberships = const [], this.organisation,
  });
  factory AuthResponse.fromJson(Map<String, dynamic> j) {
    // Handle both login (has memberships) and org-signup (has organisation)
    final memberships = (j['memberships'] as List? ?? [])
        .map((m) => MembershipInfo.fromJson(m)).toList();
    return AuthResponse(
      access: j['access'] ?? '',
      refresh: j['refresh'] ?? '',
      user: j['user'] != null ? UserProfile.fromJson(j['user']) : null,
      memberships: memberships,
      organisation: j['organisation'] != null
          ? OrganisationInfo.fromJson(j['organisation'])
          : (memberships.isNotEmpty ? memberships.first.organisation : null),
    );
  }
}

class AppSession {
  final UserProfile user;
  final String accessToken;
  final String refreshToken;
  final String activeRole;
  final OrganisationInfo organisation;
  final BranchInfo? branch;
  final int membershipId;
  const AppSession({
    required this.user, required this.accessToken, required this.refreshToken,
    required this.activeRole, required this.organisation,
    this.branch, required this.membershipId,
  });
  bool get isOrgOwner    => activeRole == 'ORG_OWNER';
  bool get isOrgAdmin    => activeRole == 'ORG_ADMIN' || activeRole == 'ORG_OWNER';
  bool get isBranchAdmin => activeRole == 'BRANCH_ADMIN';
  bool get isTeacher     => activeRole == 'TEACHER';
  bool get isStaff       => activeRole == 'STAFF';
  bool get isStudent     => activeRole == 'STUDENT';
  bool get isParent      => activeRole == 'PARENT';
  bool get isAdmin       => isOrgOwner || isOrgAdmin || isBranchAdmin;
  bool get canManageFinances  => isOrgOwner || isOrgAdmin;
  bool get canViewAnalytics   => isOrgOwner || isOrgAdmin;
  bool get canManageStudents  => isAdmin || isStaff;
  bool get canMarkAttendance  => isTeacher || isStaff || isAdmin;
  bool get canUploadMaterials => isTeacher || isAdmin;
}
