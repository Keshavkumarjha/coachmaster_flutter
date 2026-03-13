// test/unit/pricing_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:coachmaster/core/constants/pricing_constants.dart';

void main() {
  group('PricingConstants', () {
    test('FREE tier covers 0–49 students', () {
      final t = PricingConstants.getTierForStudentCount(0);
      expect(t.code, equals('FREE'));
      expect(t.isFree, isTrue);

      final t2 = PricingConstants.getTierForStudentCount(49);
      expect(t2.code, equals('FREE'));
    });

    test('STARTER tier at 50 students', () {
      final t = PricingConstants.getTierForStudentCount(50);
      expect(t.code, equals('STARTER'));
      expect(t.pricePerMonth, equals(299));
    });

    test('GROWTH tier at 101 students', () {
      final t = PricingConstants.getTierForStudentCount(101);
      expect(t.code, equals('GROWTH'));
      expect(t.pricePerMonth, equals(499));
    });

    test('PRO tier at 201 students', () {
      final t = PricingConstants.getTierForStudentCount(201);
      expect(t.code, equals('PRO'));
    });

    test('ENTERPRISE tier at 400 students', () {
      final t = PricingConstants.getTierForStudentCount(400);
      expect(t.code, equals('ENTERPRISE'));
      expect(t.maxStudents, isNull); // unlimited
    });

    test('Suggested upgrade returns next tier', () {
      final next = PricingConstants.getSuggestedUpgrade('FREE');
      expect(next?.code, equals('STARTER'));

      final next2 = PricingConstants.getSuggestedUpgrade('GROWTH');
      expect(next2?.code, equals('PRO'));

      // ENTERPRISE has no upgrade
      final noNext = PricingConstants.getSuggestedUpgrade('ENTERPRISE');
      expect(noNext, isNull);
    });

    test('Welcome bonus is ₹100', () {
      expect(PricingConstants.welcomeBonusAmount, equals(100.0));
    });

    test('Referral bonus is ₹100', () {
      expect(PricingConstants.referralBonusAmount, equals(100.0));
    });
  });
}
