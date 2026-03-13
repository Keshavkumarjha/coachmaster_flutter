// lib/core/constants/pricing_constants.dart
// ─── SaaS Pricing Tiers ──────────────────────────────────────────────────────

class PricingTier {
  final String code;
  final String name;
  final int minStudents;
  final int? maxStudents;
  final int pricePerMonth;
  final String description;
  final List<String> features;
  const PricingTier({required this.code,required this.name,required this.minStudents,required this.maxStudents,required this.pricePerMonth,required this.description,required this.features});
  bool get isFree => pricePerMonth == 0;
  String get priceLabel => isFree ? 'FREE' : '₹$pricePerMonth/mo';
  String get studentRangeLabel {
    if (maxStudents == null) return '$minStudents+ students';
    if (minStudents == 0) return 'Up to $maxStudents students';
    return '$minStudents–$maxStudents students';
  }
}

class PricingAddOn {
  final String code;
  final String name;
  final int pricePerMonth;
  final String description;
  final String icon;
  const PricingAddOn({required this.code,required this.name,required this.pricePerMonth,required this.description,required this.icon});
  String get priceLabel => '₹$pricePerMonth/mo';
}

class PricingConstants {
  PricingConstants._();

  /// Welcome bonus credited to every new user (valid 6 months)
  static const double welcomeBonusAmount = 100.0;
  static const int welcomeBonusValidityMonths = 6;

  /// Referrer earns this when referred user pays first paid month
  static const double referralBonusAmount = 100.0;
  /// Referred user gets 1 free month on registration
  static const int referralFreeMonths = 1;

  static const List<PricingTier> tiers = [
    PricingTier(
      code: 'FREE',name: 'Free',minStudents: 0,maxStudents: 49,pricePerMonth: 0,
      description: 'Up to 49 students — completely free forever',
      features: ['Up to 49 students','Basic attendance','Basic timetable','Community support'],
    ),
    PricingTier(
      code: 'STARTER',name: 'Starter',minStudents: 50,maxStudents: 100,pricePerMonth: 299,
      description: 'Perfect for small coaching institutes',
      features: ['Up to 100 students','Attendance tracking','Fee management','Study materials','Email support'],
    ),
    PricingTier(
      code: 'GROWTH',name: 'Growth',minStudents: 101,maxStudents: 200,pricePerMonth: 499,
      description: 'Growing institutes with advanced needs',
      features: ['Up to 200 students','All Starter features','Advanced analytics','WhatsApp notifications','Parent portal'],
    ),
    PricingTier(
      code: 'PRO',name: 'Pro',minStudents: 201,maxStudents: 300,pricePerMonth: 599,
      description: 'Established institutes at scale',
      features: ['Up to 300 students','All Growth features','Multi-branch support','Dedicated user roles','Priority support'],
    ),
    PricingTier(
      code: 'ENTERPRISE',name: 'Enterprise',minStudents: 301,maxStudents: null,pricePerMonth: 999,
      description: 'Large institutes — unlimited scale',
      features: ['300+ students (unlimited)','All Pro features','Geo-fenced attendance','ID card generation','Custom RBAC roles','Dedicated account manager'],
    ),
  ];

  static const List<PricingAddOn> addOns = [
    PricingAddOn(code: 'PARENT_LOGIN',name: 'Parent Login',pricePerMonth: 99,description: 'Allow all parents to log in and track their child\'s progress',icon: 'parent'),
    PricingAddOn(code: 'DEDICATED_USER',name: 'Dedicated User',pricePerMonth: 149,description: 'Create custom privileged accounts: Manager, Branch Head, Coordinator',icon: 'admin'),
  ];

  static PricingTier getTierForStudentCount(int count) {
    for (final tier in tiers) {
      if (tier.maxStudents == null || count <= tier.maxStudents!) return tier;
    }
    return tiers.last;
  }

  static PricingTier? getSuggestedUpgrade(String currentCode) {
    final idx = tiers.indexWhere((t) => t.code == currentCode);
    if (idx == -1 || idx >= tiers.length - 1) return null;
    return tiers[idx + 1];
  }
}
