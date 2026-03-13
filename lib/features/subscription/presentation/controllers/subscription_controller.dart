// lib/features/subscription/presentation/controllers/subscription_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/models/subscription_models.dart';

// FullSubscriptionState is defined in subscription_models.dart

final subscriptionProvider = FutureProvider<FullSubscriptionState>((ref) async {
  if (AppConstants.useMockData) {
    await Future.delayed(const Duration(milliseconds: 700));
    return MockSubscription.state;
  }

  final api = ref.read(apiClientProvider);
  try {
    final results = await Future.wait([
      api.get(ApiEndpoints.subscription),
      api.get(ApiEndpoints.subscriptionUsage),
      api.get(ApiEndpoints.credits).catchError((_) => null),
      api.get(ApiEndpoints.referral).catchError((_) => null),
    ]);
    final detail  = SubscriptionDetail.fromJson(results[0]?.data ?? {});
    final usage   = SubscriptionUsage.fromJson(results[1]?.data ?? {});
    final credits = results[2] != null
        ? CreditBalance.fromJson(results[2]!.data ?? {})
        : CreditBalance.empty();
    final referral = results[3] != null
        ? ReferralInfo.fromJson(results[3]!.data ?? {})
        : ReferralInfo(
            referralCode: '', referralLink: '',
            totalReferrals: 0, paidReferrals: 0,
            totalEarned: 0, pendingBalance: 0, entries: []);
    return FullSubscriptionState(
        detail: detail, usage: usage, credits: credits, referral: referral);
  } catch (_) {
    return MockSubscription.state; // graceful fallback
  }
});

// ── Upgrade action ────────────────────────────────────────────────────────────
final upgradeProvider =
    StateNotifierProvider<UpgradeController, AsyncValue<String?>>((ref) =>
        UpgradeController(ref.read(apiClientProvider), ref));

class UpgradeController extends StateNotifier<AsyncValue<String?>> {
  final dynamic _api;
  final Ref _ref;
  UpgradeController(this._api, this._ref) : super(const AsyncData(null));

  Future<String?> upgrade(String planCode, {bool applyWallet = true}) async {
    state = const AsyncLoading();
    try {
      if (AppConstants.useMockData) {
        await Future.delayed(const Duration(milliseconds: 800));
        final msg = 'Switched to $planCode plan successfully!';
        state = AsyncData(msg);
        _ref.invalidate(subscriptionProvider);
        return msg;
      }
      final res = await _api.post(
        ApiEndpoints.subscriptionUpgrade,
        data: UpgradePlanRequest(planCode: planCode, applyWallet: applyWallet).toJson(),
      );
      final msg = res.data['message'] ?? 'Plan updated!';
      state = AsyncData(msg);
      _ref.invalidate(subscriptionProvider);
      return msg;
    } catch (e, s) {
      state = AsyncError(e, s);
      return null;
    }
  }
}
