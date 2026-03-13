// lib/features/auth/data/repositories/auth_repository.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_models.dart';

abstract class IAuthRepository {
  Future<AuthResponse> login(LoginRequest req);
  Future<AuthResponse> orgSignup(OrgSignupRequest req);
  Future<void> branchJoin(BranchJoinRequest req);
  Future<void> forgotPassword(String mobile);
  Future<void> resetPassword(String mobile, String otp, String password);
  Future<bool> isLoggedIn();
  Future<void> clearSession();
}

class AuthRepository implements IAuthRepository {
  final ApiClient _api;
  final FlutterSecureStorage _storage;
  AuthRepository(this._api, this._storage);

  @override
  Future<AuthResponse> login(LoginRequest req) async {
    final res  = await _api.post(ApiEndpoints.login, data: req.toJson());
    final auth = AuthResponse.fromJson(res.data);
    await _persist(auth);
    return auth;
  }

  @override
  Future<AuthResponse> orgSignup(OrgSignupRequest req) async {
    final res  = await _api.post(ApiEndpoints.orgSignup, data: req.toJson());
    final auth = AuthResponse.fromJson(res.data);
    await _persist(auth);
    return auth;
  }

  @override
  Future<void> branchJoin(BranchJoinRequest req) =>
      _api.post(ApiEndpoints.branchJoin, data: req.toJson());

  @override
  Future<void> forgotPassword(String mobile) =>
      _api.post(ApiEndpoints.forgotPassword, data: {'mobile': mobile});

  @override
  Future<void> resetPassword(String mobile, String otp, String password) =>
      _api.post(ApiEndpoints.resetPassword,
          data: {'mobile': mobile, 'otp': otp, 'new_password': password});

  @override
  Future<bool> isLoggedIn() async {
    final t = await _storage.read(key: AppConstants.accessTokenKey);
    return t != null && t.isNotEmpty;
  }

  @override
  Future<void> clearSession() => _storage.deleteAll();

  Future<void> _persist(AuthResponse auth) async {
    await _storage.write(key: AppConstants.accessTokenKey,  value: auth.access);
    await _storage.write(key: AppConstants.refreshTokenKey, value: auth.refresh);
    final org  = auth.organisation ?? auth.memberships.firstOrNull?.organisation;
    final role = auth.memberships.firstOrNull?.role ?? 'ORG_OWNER';
    if (org != null) {
      await _storage.write(key: AppConstants.kOrgPublicId, value: org.publicId);
    }
    await _storage.write(key: AppConstants.kUserRole, value: role);
  }
}
