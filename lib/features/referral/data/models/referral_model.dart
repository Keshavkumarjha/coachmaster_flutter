// lib/features/referral/data/models/referral_model.dart
// ReferralInfo and ReferralEntry are defined in subscription_models.dart
// This file re-exports them for backwards compatibility.
export '../../../subscription/data/models/subscription_models.dart'
    show ReferralInfo, ReferralEntry;

// WalletInfo (standalone - not in subscription_models)
class WalletInfo {
  final double totalBalance;
  final double welcomeBonus;
  final DateTime? welcomeBonusExpiry;
  final bool welcomeBonusUsed;
  final double referralBalance;
  const WalletInfo({
    required this.totalBalance,
    required this.welcomeBonus,
    this.welcomeBonusExpiry,
    required this.welcomeBonusUsed,
    required this.referralBalance,
  });
}
