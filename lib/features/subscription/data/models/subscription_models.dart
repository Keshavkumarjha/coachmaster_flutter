// lib/features/subscription/data/models/subscription_models.dart
// Plain Dart models — no code generation needed

class SubscriptionPlanResponse {
  final String code;
  final String name;
  final double priceMonthlyInr;
  final int? studentLimit;
  final int? branchLimit;
  final int? teacherLimit;
  final bool featureWhatsappMarketing;
  final bool featureIdCards;
  final bool featureReviews;
  final bool featureTests;
  final bool featureGeoAttendance;
  const SubscriptionPlanResponse({
    required this.code, required this.name, required this.priceMonthlyInr,
    this.studentLimit, this.branchLimit, this.teacherLimit,
    this.featureWhatsappMarketing = false, this.featureIdCards = true,
    this.featureReviews = true, this.featureTests = true,
    this.featureGeoAttendance = true,
  });
  factory SubscriptionPlanResponse.fromJson(Map<String, dynamic> j) =>
    SubscriptionPlanResponse(
      code: j['code'] ?? '', name: j['name'] ?? '',
      priceMonthlyInr: (j['price_monthly_inr'] ?? 0).toDouble(),
      studentLimit: j['student_limit'], branchLimit: j['branch_limit'],
      teacherLimit: j['teacher_limit'],
      featureWhatsappMarketing: j['feature_whatsapp_marketing'] ?? false,
      featureIdCards: j['feature_id_cards'] ?? true,
      featureReviews: j['feature_reviews'] ?? true,
      featureTests: j['feature_tests'] ?? true,
      featureGeoAttendance: j['feature_geo_attendance'] ?? true,
    );
}

class SubscriptionDetail {
  final String status;
  final SubscriptionPlanResponse plan;
  final String? startedOn;
  final String? expiresOn;
  final String? trialEndsOn;
  final int? daysRemaining;
  final bool parentLoginAddon;
  final int dedicatedUserSlots;
  final String planCode;
  const SubscriptionDetail({
    required this.status, required this.plan,
    this.startedOn, this.expiresOn, this.trialEndsOn, this.daysRemaining,
    this.parentLoginAddon = false, this.dedicatedUserSlots = 0,
    required this.planCode,
  });
  factory SubscriptionDetail.fromJson(Map<String, dynamic> j) {
    final plan = SubscriptionPlanResponse.fromJson(j['plan'] ?? {});
    return SubscriptionDetail(
      status: j['status'] ?? 'TRIAL',
      plan: plan,
      startedOn: j['started_on'],
      expiresOn: j['expires_on'],
      trialEndsOn: j['trial_ends_on'],
      daysRemaining: j['days_remaining'],
      parentLoginAddon: j['parent_login_addon'] ?? false,
      dedicatedUserSlots: j['dedicated_user_slots'] ?? 0,
      planCode: plan.code,
    );
  }
}

class SubscriptionUsage {
  final int studentCount;
  final int? studentLimit;
  final int teacherCount;
  final int? teacherLimit;
  final int branchCount;
  final int? branchLimit;
  const SubscriptionUsage({
    required this.studentCount, this.studentLimit,
    required this.teacherCount, this.teacherLimit,
    required this.branchCount, this.branchLimit,
  });
  factory SubscriptionUsage.fromJson(Map<String, dynamic> j) =>
    SubscriptionUsage(
      studentCount: j['student_count'] ?? 0,
      studentLimit: j['student_limit'],
      teacherCount: j['teacher_count'] ?? 0,
      teacherLimit: j['teacher_limit'],
      branchCount: j['branch_count'] ?? 0,
      branchLimit: j['branch_limit'],
    );
}

class CreditBalance {
  final double balance;
  final double welcomeBonusAmount;
  final String? welcomeBonusExpiresOn;
  final bool welcomeBonusUsed;
  final double referralEarned;
  final int referralCount;
  final String referralCode;
  const CreditBalance({
    required this.balance, required this.welcomeBonusAmount,
    this.welcomeBonusExpiresOn, required this.welcomeBonusUsed,
    required this.referralEarned, required this.referralCount,
    required this.referralCode,
  });
  bool get hasWelcomeBonus => !welcomeBonusUsed && welcomeBonusAmount > 0;
  factory CreditBalance.fromJson(Map<String, dynamic> j) => CreditBalance(
    balance: (j['balance'] ?? 0).toDouble(),
    welcomeBonusAmount: (j['welcome_bonus_remaining'] ?? 0).toDouble(),
    welcomeBonusExpiresOn: j['welcome_bonus_expires_on'],
    welcomeBonusUsed: j['welcome_bonus_used'] ?? false,
    referralEarned: (j['referral_balance'] ?? 0).toDouble(),
    referralCount: j['total_paid_referrals'] ?? 0,
    referralCode: j['referral_code'] ?? '',
  );
  factory CreditBalance.empty() => const CreditBalance(
    balance: 0, welcomeBonusAmount: 100, welcomeBonusUsed: false,
    referralEarned: 0, referralCount: 0, referralCode: '',
  );
}

class ReferralEntry {
  final String orgName;
  final String joinedAt;
  final String status;
  final double reward;
  const ReferralEntry({
    required this.orgName, required this.joinedAt,
    required this.status, required this.reward,
  });
  factory ReferralEntry.fromJson(Map<String, dynamic> j) => ReferralEntry(
    orgName: j['org_name'] ?? '', joinedAt: j['joined_at'] ?? '',
    status: j['status'] ?? '', reward: (j['reward'] ?? 0).toDouble(),
  );
}

class ReferralInfo {
  final String referralCode;
  final String referralLink;
  final int totalReferrals;
  final int paidReferrals;
  final double totalEarned;
  final double pendingBalance;
  final List<ReferralEntry> entries;
  const ReferralInfo({
    required this.referralCode, required this.referralLink,
    required this.totalReferrals, required this.paidReferrals,
    required this.totalEarned, required this.pendingBalance,
    required this.entries,
  });
  factory ReferralInfo.fromJson(Map<String, dynamic> j) => ReferralInfo(
    referralCode: j['referral_code'] ?? '',
    referralLink: j['referral_link'] ?? '',
    totalReferrals: j['total_referrals'] ?? 0,
    paidReferrals: j['paid_referrals'] ?? 0,
    totalEarned: (j['total_earned'] ?? 0).toDouble(),
    pendingBalance: (j['pending_balance'] ?? 0).toDouble(),
    entries: (j['entries'] as List? ?? [])
        .map((e) => ReferralEntry.fromJson(e)).toList(),
  );
}

class UpgradePlanRequest {
  final String planCode;
  final bool applyWallet;
  const UpgradePlanRequest({required this.planCode, this.applyWallet = true});
  Map<String, dynamic> toJson() => {
    'plan_code': planCode, 'apply_wallet': applyWallet,
  };
}

// ── Composite state (used by controller + mock data) ─────────────────────────
class FullSubscriptionState {
  final SubscriptionDetail detail;
  final SubscriptionUsage  usage;
  final CreditBalance      credits;
  final ReferralInfo       referral;
  const FullSubscriptionState({
    required this.detail,
    required this.usage,
    required this.credits,
    required this.referral,
  });
}
