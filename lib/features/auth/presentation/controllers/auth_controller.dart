// lib/features/auth/presentation/controllers/auth_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_data.dart';
import '../../data/models/auth_models.dart';

// ─── Core providers ───────────────────────────────────────────────────────────
final secureStorageProvider = Provider<FlutterSecureStorage>(
    (_) => const FlutterSecureStorage());

final apiClientProvider = Provider<ApiClient>(
    (ref) => ApiClient(ref.read(secureStorageProvider)));

// ─── Auth controller ──────────────────────────────────────────────────────────
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<bool?>>((ref) {
  return AuthController(
    ref.read(apiClientProvider),
    ref.read(secureStorageProvider),
  );
});

class AuthController extends StateNotifier<AsyncValue<bool?>> {
  final ApiClient _client;
  final FlutterSecureStorage _storage;
  AuthController(this._client, this._storage) : super(const AsyncData(null));

  Future<void> login(String mobile, String password) async {
    state = const AsyncLoading();
    try {
      AuthResponse auth;

      if (AppConstants.useMockData) {
        // ── Mock mode ────────────────────────────────────────────────────
        await Future.delayed(const Duration(milliseconds: 800)); // simulate network
        if (!MockAuth.validate(mobile, password)) {
          state = AsyncError(
            'Invalid credentials. Demo: 9999999999 / Demo@1234',
            StackTrace.current,
          );
          return;
        }
        auth = MockAuth.fakeResponse(mobile);
      } else {
        // ── Real API ─────────────────────────────────────────────────────
        final res = await _client.post(
          ApiEndpoints.login,
          data: LoginRequest(mobile: mobile, password: password).toJson(),
        );
        auth = AuthResponse.fromJson(res.data);
      }

      await _persist(auth);
      state = const AsyncData(true);
    } catch (e, s) {
      state = AsyncError(_friendly(e), s);
    }
  }

  Future<void> orgSignup({
    required String orgName,
    required String ownerName,
    required String mobile,
    required String password,
    String? referralCode,
  }) async {
    state = const AsyncLoading();
    try {
      AuthResponse auth;

      if (AppConstants.useMockData) {
        await Future.delayed(const Duration(milliseconds: 1000));
        auth = MockAuth.fakeResponse(mobile);
        // Override name for signup
        auth = AuthResponse(
          access: auth.access, refresh: auth.refresh,
          user: UserProfile(id: 1, mobile: mobile, fullName: ownerName),
          memberships: auth.memberships,
          organisation: OrganisationInfo(
            id: 1, publicId: 'NEW001', name: orgName,
            slug: orgName.toLowerCase().replaceAll(' ', '-'),
            ownerName: ownerName, status: 'ACTIVE',
          ),
        );
      } else {
        final res = await _client.post(
          ApiEndpoints.orgSignup,
          data: OrgSignupRequest(
            orgName: orgName, ownerName: ownerName,
            ownerMobile: mobile, password: password,
            referralCode: referralCode,
          ).toJson(),
        );
        auth = AuthResponse.fromJson(res.data);
      }

      await _persist(auth);
      state = const AsyncData(true);
    } catch (e, s) {
      state = AsyncError(_friendly(e), s);
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    state = const AsyncData(false);
  }

  Future<void> _persist(AuthResponse auth) async {
    await _storage.write(key: AppConstants.accessTokenKey,  value: auth.access);
    await _storage.write(key: AppConstants.refreshTokenKey, value: auth.refresh);
    final org  = auth.organisation ?? auth.memberships.firstOrNull?.organisation;
    final role = auth.memberships.firstOrNull?.role ?? 'ORG_OWNER';
    final name = auth.user?.fullName ?? '';
    final mobile = auth.user?.mobile ?? '';
    if (org != null) {
      await _storage.write(key: AppConstants.kOrgPublicId, value: org.publicId);
      await _storage.write(key: AppConstants.kOrgName, value: org.name);
    }
    await _storage.write(key: AppConstants.kUserRole,   value: role);
    await _storage.write(key: AppConstants.kUserName,   value: name);
    await _storage.write(key: AppConstants.kUserMobile, value: mobile);
  }

  String _friendly(Object e) {
    final msg = e.toString();
    if (msg.contains('401') || msg.contains('credentials') || msg.contains('Invalid'))
      return 'Invalid mobile number or password';
    if (msg.contains('SocketException') || msg.contains('Failed host lookup') ||
        msg.contains('Network') || msg.contains('connection'))
      return 'No internet connection. Please check your network and retry.';
    if (msg.contains('timeout'))
      return 'Request timed out. Please retry.';
    if (msg.contains('500'))
      return 'Server error. Please try again later.';
    return msg.replaceAll('Exception: ', '').replaceAll('DioException: ', '').trim();
  }
}
