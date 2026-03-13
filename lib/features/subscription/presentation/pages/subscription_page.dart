// lib/features/subscription/presentation/pages/subscription_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/pricing_constants.dart';
import '../controllers/subscription_controller.dart';
import '../../data/models/subscription_models.dart';
import '../widgets/plan_card.dart';
import '../widgets/addon_card.dart';
import '../widgets/wallet_banner.dart';
import '../widgets/usage_progress_card.dart';

class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Subscription & Plans'),
        leading: context.canPop()
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop())
            : null,
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) => _Body(data: data, ref: ref),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final FullSubscriptionState data;
  final WidgetRef ref;
  const _Body({required this.data, required this.ref});

  @override
  Widget build(BuildContext context) {
    final tiers  = PricingConstants.tiers;
    final addOns = PricingConstants.addOns;
    final credits = data.credits;
    final current = PricingConstants.getTierForStudentCount(data.usage.studentCount ?? 0);
    final suggested = PricingConstants.getSuggestedUpgrade(data.detail.planCode);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Wallet banner
        WalletBanner(
          walletBalance: credits.balance,
          welcomeBonusRemaining: credits.welcomeBonusAmount,
          welcomeBonusExpiresOn: credits.welcomeBonusExpiresOn != null
              ? DateTime.tryParse(credits.welcomeBonusExpiresOn!)
              : null,
        ),
        const SizedBox(height: 16),

        // Usage progress
        UsageProgressCard(usage: data.usage),
        const SizedBox(height: 16),

        // Current plan header
        _SectionTitle('Current Plan', 'Active subscription'),
        const SizedBox(height: 10),
        _CurrentPlanCard(detail: data.detail, studentCount: data.usage.studentCount),
        if (suggested != null) ...[
          const SizedBox(height: 10),
          _UpgradeSuggestion(tier: suggested, count: data.usage.studentCount),
        ],

        // Plans
        const SizedBox(height: 24),
        _SectionTitle('All Plans', 'Choose the right plan'),
        const SizedBox(height: 12),
        ...tiers.map((tier) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: PlanCard(
            tier: tier,
            isCurrent: tier.code == data.detail.planCode,
            isRecommended: tier.code == suggested?.code,
            studentCount: data.usage.studentCount,
            walletBalance: credits.balance,
            onSelect: () => _confirmUpgrade(context, tier, credits.balance),
          ),
        )),

        // Add-ons
        const SizedBox(height: 24),
        _SectionTitle('Add-Ons', 'Extend with powerful features'),
        const SizedBox(height: 12),
        ...addOns.map((addon) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AddonCard(
            addon: addon,
            isActive: addon.code == 'PARENT_LOGIN'
                ? data.detail.parentLoginAddon
                : data.detail.dedicatedUserSlots > 0,
            onToggle: () {},
          ),
        )),

        // Referral
        const SizedBox(height: 24),
        _SectionTitle('Refer & Earn', 'Invite institutes and earn ₹${PricingConstants.referralBonusAmount.toInt()}'),
        const SizedBox(height: 12),
        _ReferralCard(referral: data.referral),

        const SizedBox(height: 40),
      ]),
    );
  }

  void _confirmUpgrade(BuildContext context, PricingTier tier, double wallet) {
    final effective = (tier.pricePerMonth - wallet).clamp(0, double.infinity).toInt();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Switch to ${tier.name}'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Plan: ${tier.priceLabel}'),
          if (!tier.isFree && wallet > 0) ...[
            Text('Wallet: -₹${wallet.toInt()}', style: const TextStyle(color: AppColors.success)),
            Text('You pay: ₹$effective/mo', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
          if (tier.isFree) const Text('✓ FREE forever!', style: TextStyle(color: AppColors.success)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(upgradeProvider.notifier).upgrade(tier.code);
              ref.invalidate(subscriptionProvider);
            },
            child: Text(tier.isFree ? 'Switch to Free' : 'Subscribe ₹$effective/mo'),
          ),
        ],
      ),
    );
  }
}

// ─── Current plan card ────────────────────────────────────────────────────────
class _CurrentPlanCard extends StatelessWidget {
  final SubscriptionDetail detail;
  final int studentCount;
  const _CurrentPlanCard({required this.detail, required this.studentCount});

  @override
  Widget build(BuildContext context) {
    final limit = detail.plan.studentLimit;
    final pct = (limit != null && limit > 0)
        ? (studentCount / limit).clamp(0.0, 1.0)
        : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF7C3AED)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(detail.plan.name,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            Text(detail.plan.priceMonthlyInr == 0
                ? 'FREE forever'
                : '₹${detail.plan.priceMonthlyInr.toInt()}/month',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(detail.status,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Students', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text('$studentCount / ${limit ?? "∞"}',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
                pct > 0.85 ? AppColors.warning : Colors.white),
            minHeight: 6,
          ),
        ),
        if (detail.daysRemaining != null && detail.plan.priceMonthlyInr > 0) ...[
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.calendar_today_outlined, color: Colors.white70, size: 14),
            const SizedBox(width: 6),
            Text('${detail.daysRemaining} days remaining',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ],
      ]),
    );
  }
}

class _UpgradeSuggestion extends StatelessWidget {
  final PricingTier tier;
  final int count;
  const _UpgradeSuggestion({required this.tier, required this.count});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.warning.withOpacity(0.1),
      border: Border.all(color: AppColors.warning.withOpacity(0.5)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(children: [
      const Icon(Icons.trending_up, color: AppColors.warning, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(
        'Approaching limit. Consider upgrading to ${tier.name} (${tier.studentRangeLabel})',
        style: const TextStyle(color: AppColors.warning, fontSize: 13),
      )),
    ]),
  );
}

class _ReferralCard extends StatelessWidget {
  final ReferralInfo referral;
  const _ReferralCard({required this.referral});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.share, color: AppColors.primary),
        SizedBox(width: 8),
        Text('Your Referral Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      ]),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            referral.referralCode.isEmpty ? 'Loading...' : referral.referralCode,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                letterSpacing: 2, color: AppColors.primary),
          ),
          IconButton(
            icon: const Icon(Icons.copy_outlined, color: AppColors.primary),
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Code copied!'))),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      _Row(Icons.person_add, 'Invite institutes using your code'),
      _Row(Icons.calendar_month, '1 free month for new institutes that join'),
      _Row(Icons.currency_rupee, '₹${PricingConstants.referralBonusAmount.toInt()} earned when they pay first paid month'),
      if (referral.totalEarned > 0) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 16),
            const SizedBox(width: 8),
            Text('Total earned: ₹${referral.totalEarned.toInt()} from ${referral.paidReferrals} referrals',
                style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.share),
          label: const Text('Share Referral Link'),
          onPressed: () {},
        ),
      ),
    ]),
  );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Row(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Icon(icon, size: 15, color: AppColors.textSecondary),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
    ]),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String sub;
  const _SectionTitle(this.title, this.sub);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: Theme.of(context).textTheme.titleLarge),
    Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
  ]);
}
