// lib/features/auth/data/datasources/auth_remote_datasource.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/auth_models.dart';

abstract class AuthRemoteDatasource {
  Future<AuthResponse> login(LoginRequest req);
  Future<AuthResponse> orgSignup(OrgSignupRequest req);
  Future<void> branchJoin(BranchJoinRequest req);
  Future<void> forgotPassword(String mobile);
  Future<void> resetPassword(
      {required String mobile, required String otp, required String newPassword});
  Future<void> logout();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final ApiClient _client;
  final FlutterSecureStorage _storage;
  AuthRemoteDatasourceImpl(this._client, this._storage);

  @override
  Future<AuthResponse> login(LoginRequest req) async {
    final res = await _client.post(ApiEndpoints.login, data: req.toJson());
    final auth = AuthResponse.fromJson(res.data);
    await _persistAuth(auth);
    return auth;
  }

  @override
  Future<AuthResponse> orgSignup(OrgSignupRequest req) async {
    final res = await _client.post(ApiEndpoints.orgSignup, data: req.toJson());
    final auth = AuthResponse.fromJson(res.data);
    await _persistAuth(auth);
    return auth;
  }

  @override
  Future<void> branchJoin(BranchJoinRequest req) async {
    await _client.post(ApiEndpoints.branchJoin, data: req.toJson());
  }

  @override
  Future<void> forgotPassword(String mobile) async {
    await _client.post(ApiEndpoints.forgotPassword, data: {'mobile': mobile});
  }

  @override
  Future<void> resetPassword(
      {required String mobile, required String otp, required String newPassword}) async {
    await _client.post(ApiEndpoints.resetPassword,
        data: {'mobile': mobile, 'otp': otp, 'new_password': newPassword});
  }

  @override
  Future<void> logout() => _storage.deleteAll();

  Future<void> _persistAuth(AuthResponse auth) async {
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
