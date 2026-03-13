// lib/core/constants/subscription_constants.dart
import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────
///  PRICING TIERS (Updated with FREE tier)
/// ─────────────────────────────────────────────
///
/// FREE      : 0 – 50 students  → ₹0 / month
/// STARTER   : 1 – 100 students → ₹299 / month
/// GROWTH    : 101–200 students → ₹499 / month
/// PRO       : 201–300 students → ₹599 / month
/// ENTERPRISE: 300+ students    → ₹999 / month
///
/// ─────────────────────────────────────────────
///  SPECIAL PROMOTIONS
/// ─────────────────────────────────────────────
///
/// Trial     : 1 month FREE on signup (any plan)
/// Welcome   : ₹100 credit on first login, valid 6 months,
///             usable against first paid month only
/// Referral  : Refer a new org → earn ₹100 after their
///             first paid subscription month
/// ─────────────────────────────────────────────

class PlanCode {
  PlanCode._();
  static const String free = 'FREE';
  static const String starter = 'STARTER';
  static const String growth = 'GROWTH';
  static const String pro = 'PRO';
  static const String enterprise = 'ENTERPRISE';
}

class SubscriptionPlanInfo {
  final String code;
  final String name;
  final String tagline;
  final double priceMonthly;
  final int? studentMin;
  final int? studentMax; // null = unlimited
  final List<String> features;
  final Color accentColor;
  final bool isPopular;
  final bool isFree;

  const SubscriptionPlanInfo({
    required this.code,
    required this.name,
    required this.tagline,
    required this.priceMonthly,
    this.studentMin,
    this.studentMax,
    required this.features,
    required this.accentColor,
    this.isPopular = false,
    this.isFree = false,
  });

  String get displayPrice => isFree ? 'Free' : '₹${priceMonthly.toStringAsFixed(0)}';
  String get studentRange {
    if (studentMax == null) return '${studentMin}+ students';
    return '${studentMin ?? 0}–$studentMax students';
  }
}

class SubscriptionConstants {
  SubscriptionConstants._();

  static const List<SubscriptionPlanInfo> plans = [
    SubscriptionPlanInfo(
      code: PlanCode.free,
      name: 'Free',
      tagline: 'Perfect for small centres',
      priceMonthly: 0,
      studentMin: 0,
      studentMax: 50,
      isFree: true,
      accentColor: Color(0xFF6BCB77),
      features: [
        'Up to 50 students',
        '1 branch',
        'Basic attendance',
        'Student & parent portal',
        'Fee management',
        'Study materials',
      ],
    ),
    SubscriptionPlanInfo(
      code: PlanCode.starter,
      name: 'Starter',
      tagline: 'Growing institutes',
      priceMonthly: 299,
      studentMin: 1,
      studentMax: 100,
      accentColor: Color(0xFF4D96FF),
      features: [
        'Up to 100 students',
        '2 branches',
        'Full attendance with geo-fence',
        'Student & parent portal',
        'Fee management & invoicing',
        'Homework & study materials',
        'Basic analytics',
        'WhatsApp notifications',
      ],
    ),
    SubscriptionPlanInfo(
      code: PlanCode.growth,
      name: 'Growth',
      tagline: 'Established institutes',
      priceMonthly: 499,
      studentMin: 101,
      studentMax: 200,
      isPopular: true,
      accentColor: Color(0xFFFF6B6B),
      features: [
        'Up to 200 students',
        '5 branches',
        'All Starter features',
        'Online tests & assessments',
        'ID card generation',
        'Advanced analytics',
        'Parent login add-on ready',
        'Dedicated user roles',
        'Priority support',
      ],
    ),
    SubscriptionPlanInfo(
      code: PlanCode.pro,
      name: 'Pro',
      tagline: 'Large coaching centres',
      priceMonthly: 599,
      studentMin: 201,
      studentMax: 300,
      accentColor: Color(0xFFFFB347),
      features: [
        'Up to 300 students',
        '10 branches',
        'All Growth features',
        'WhatsApp marketing campaigns',
        'Custom RBAC roles',
        'API access',
        'Dedicated account manager',
      ],
    ),
    SubscriptionPlanInfo(
      code: PlanCode.enterprise,
      name: 'Enterprise',
      tagline: 'Multi-city institute chains',
      priceMonthly: 999,
      studentMin: 301,
      studentMax: null,
      accentColor: Color(0xFF9B59B6),
      features: [
        'Unlimited students',
        'Unlimited branches',
        'All Pro features',
        'Custom integrations',
        'SLA support',
        'On-boarding assistance',
        'Custom reporting',
        'White-label option',
      ],
    ),
  ];

  // ── Add-ons ──────────────────────────────────────────
  static const double parentLoginAddonPrice = 149.0; // ₹/month
  static const double dedicatedUserAddonPrice = 199.0; // ₹/month per slot

  // ── Promotions ────────────────────────────────────────
  static const int trialDays = 30; // 1 month free trial on signup
  static const double welcomeBonusAmount = 100.0; // ₹100 welcome credit
  static const int welcomeBonusValidityMonths = 6; // 6 months validity
  static const double referralBonusAmount = 100.0; // ₹100 per successful referral
  // Referral bonus is credited AFTER the referred org completes first PAID month

  // ── Helpers ───────────────────────────────────────────
  static SubscriptionPlanInfo suggestPlan(int studentCount) {
    if (studentCount <= 50) return plans[0]; // FREE
    if (studentCount <= 100) return plans[1]; // STARTER
    if (studentCount <= 200) return plans[2]; // GROWTH
    if (studentCount <= 300) return plans[3]; // PRO
    return plans[4]; // ENTERPRISE
  }

  static SubscriptionPlanInfo planByCode(String code) {
    return plans.firstWhere(
      (p) => p.code == code,
      orElse: () => plans[0],
    );
  }

  /// Returns true if student count is within plan limits
  static bool isWithinPlanLimits(String planCode, int studentCount) {
    final plan = planByCode(planCode);
    if (plan.studentMax == null) return true;
    return studentCount <= plan.studentMax!;
  }
}
