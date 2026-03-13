"""
django_snippets/referral_wallet_views.py

NEW backend APIs needed for:
  1. Referral system (referral code, earn ₹100 after first paid month)
  2. Wallet (welcome bonus ₹100 / 6-month validity)
  3. Free tier (< 50 students)
  4. One free month for referred users

Append these models to billing/models.py
Append these views to billing/api/views.py
Add URL patterns to apps/api/urls.py
Run migrations after adding models.

Usage in urls.py:
  path("wallet/",              WalletView.as_view(),          name="wallet"),
  path("referral/",            ReferralInfoView.as_view(),    name="referral-info"),
  path("referral/claim/",      ClaimReferralBonusView.as_view(), name="referral-claim"),
"""

from __future__ import annotations
import uuid
import random
import string
from decimal import Decimal
from datetime import date, timedelta

from django.conf import settings
from django.db import models, transaction
from django.utils import timezone
from rest_framework import serializers, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.common.models import TimeStampedModel
from apps.common.permissions import IsBranchAdmin
from apps.billing.models import OrganisationSubscription, SubscriptionPlan

# ─────────────────────────────────────────────────────────────────────────────
# MODELS  (add to billing/models.py)
# ─────────────────────────────────────────────────────────────────────────────

def generate_referral_code(length: int = 8) -> str:
    chars = string.ascii_uppercase + string.digits
    return "CM" + "".join(random.choices(chars, k=length))


class OrgWallet(TimeStampedModel):
    """
    Per-organisation wallet.
    Balance sources:
      - welcome_bonus  : ₹100 credited on first signup (expires in 6 months)
      - referral_bonus : ₹100 per referred org that pays first month
    """
    organisation = models.OneToOneField(
        "orgs.Organisation", on_delete=models.CASCADE, related_name="wallet"
    )
    referral_code = models.CharField(max_length=16, unique=True, editable=False)
    referred_by   = models.ForeignKey(
        "orgs.Organisation", on_delete=models.SET_NULL,
        null=True, blank=True, related_name="referred_orgs"
    )

    # Welcome bonus
    welcome_bonus_amount  = models.DecimalField(max_digits=10, decimal_places=2, default=Decimal("100.00"))
    welcome_bonus_credited_on = models.DateField(null=True, blank=True)
    welcome_bonus_expires_on  = models.DateField(null=True, blank=True)
    welcome_bonus_used    = models.BooleanField(default=False)

    # Referral earnings
    referral_balance      = models.DecimalField(max_digits=12, decimal_places=2, default=Decimal("0.00"))

    class Meta:
        db_table = "bill_org_wallet"

    def save(self, *args, **kwargs):
        if not self.referral_code:
            code = generate_referral_code()
            while OrgWallet.objects.filter(referral_code=code).exists():
                code = generate_referral_code()
            self.referral_code = code
        super().save(*args, **kwargs)

    @property
    def welcome_bonus_remaining(self) -> Decimal:
        if self.welcome_bonus_used:
            return Decimal("0.00")
        if self.welcome_bonus_expires_on and date.today() > self.welcome_bonus_expires_on:
            return Decimal("0.00")
        return self.welcome_bonus_amount

    @property
    def total_balance(self) -> Decimal:
        return self.welcome_bonus_remaining + self.referral_balance

    def credit_welcome_bonus(self):
        """Called when org is first created."""
        self.welcome_bonus_credited_on = date.today()
        self.welcome_bonus_expires_on  = date.today() + timedelta(days=30 * 6)  # 6 months
        self.save(update_fields=["welcome_bonus_credited_on", "welcome_bonus_expires_on"])

    def use_wallet_balance(self, amount: Decimal) -> Decimal:
        """
        Deduct from wallet for subscription payment.
        Returns amount actually deducted.
        """
        available = self.total_balance
        deducted  = min(available, amount)
        # Use welcome bonus first, then referral balance
        wb = self.welcome_bonus_remaining
        if deducted <= wb:
            self.welcome_bonus_used = True
        else:
            self.welcome_bonus_used = True
            self.referral_balance -= (deducted - wb)
        self.save(update_fields=["welcome_bonus_used", "referral_balance"])
        return deducted

    def credit_referral_bonus(self, amount: Decimal = Decimal("100.00")):
        """Called when a referred org pays their first month."""
        self.referral_balance += amount
        self.save(update_fields=["referral_balance"])


class ReferralEntry(TimeStampedModel):
    """
    Track each referral relationship and reward status.
    """
    class Status(models.TextChoices):
        PENDING  = "PENDING",  "Pending — referred org hasn't paid yet"
        REWARDED = "REWARDED", "Rewarded — ₹100 credited to referrer"
        INVALID  = "INVALID",  "Invalid"

    referrer_wallet = models.ForeignKey(OrgWallet, on_delete=models.CASCADE, related_name="referral_entries")
    referred_org    = models.OneToOneField("orgs.Organisation", on_delete=models.CASCADE, related_name="referral_entry")
    status          = models.CharField(max_length=10, choices=Status.choices, default=Status.PENDING)
    reward_amount   = models.DecimalField(max_digits=10, decimal_places=2, default=Decimal("100.00"))
    rewarded_at     = models.DateTimeField(null=True, blank=True)
    free_month_granted = models.BooleanField(default=False)

    class Meta:
        db_table = "bill_referral_entry"


# ─────────────────────────────────────────────────────────────────────────────
# SIGNALS  (add to billing/apps.py ready() or signals.py)
# ─────────────────────────────────────────────────────────────────────────────

def on_org_created(sender, instance, created, **kwargs):
    """Auto-create wallet + credit welcome bonus when org is created."""
    if created:
        wallet = OrgWallet.objects.create(organisation=instance)
        wallet.credit_welcome_bonus()


def on_subscription_activated(sender, instance, created, **kwargs):
    """
    When an org pays their first month (status goes ACTIVE from TRIAL),
    check if they were referred and reward the referrer.
    Also: grant free month if referred user has referral_entry.
    """
    if not created:
        # Detect first activation (trial → active)
        if instance.status == "ACTIVE":
            try:
                entry = ReferralEntry.objects.get(referred_org=instance.organisation, status="PENDING")
                if not entry.free_month_granted:
                    # Extend subscription by 1 month as free referral benefit (already handled at signup)
                    pass
                entry.status = "REWARDED"
                entry.rewarded_at = timezone.now()
                entry.save()
                entry.referrer_wallet.credit_referral_bonus()
            except ReferralEntry.DoesNotExist:
                pass


# Register in billing/apps.py:
# from django.db.models.signals import post_save
# from apps.orgs.models import Organisation
# from apps.billing.models import OrganisationSubscription
# post_save.connect(on_org_created, sender=Organisation)
# post_save.connect(on_subscription_activated, sender=OrganisationSubscription)


# ─────────────────────────────────────────────────────────────────────────────
# UPDATED OrgSignupSerializer  (accounts/api/serializers.py addition)
# ─────────────────────────────────────────────────────────────────────────────
"""
Add referral_code field to OrgSignupSerializer.save():

    referral_code = validated_data.pop('referral_code', None)
    # ... create org + user as before ...
    if referral_code:
        try:
            referrer_wallet = OrgWallet.objects.get(referral_code=referral_code)
            # Link the new org as referred
            org_wallet = OrgWallet.objects.get(organisation=org)
            org_wallet.referred_by = referrer_wallet.organisation
            org_wallet.save()
            # Create referral entry
            ReferralEntry.objects.create(
                referrer_wallet=referrer_wallet,
                referred_org=org,
            )
            # Grant 1 free month: extend trial by 30 days
            sub = OrganisationSubscription.objects.get(organisation=org)
            sub.trial_ends_on = sub.trial_ends_on + timedelta(days=30)
            sub.save()
        except OrgWallet.DoesNotExist:
            pass  # Invalid referral code, ignore silently
"""


# ─────────────────────────────────────────────────────────────────────────────
# UPDATED SUBSCRIPTION PLAN  — Free tier for < 50 students
# ─────────────────────────────────────────────────────────────────────────────
"""
Run this management command or data migration to seed plans:

from apps.billing.models import SubscriptionPlan, PlanCode
from decimal import Decimal

plans = [
    dict(code='FREE',       name='Free',       price_monthly_inr=Decimal('0'),   student_limit=49),
    dict(code='STARTER',    name='Starter',    price_monthly_inr=Decimal('299'), student_limit=100),
    dict(code='GROWTH',     name='Growth',     price_monthly_inr=Decimal('499'), student_limit=200),
    dict(code='PRO',        name='Pro',        price_monthly_inr=Decimal('599'), student_limit=300),
    dict(code='ENTERPRISE', name='Enterprise', price_monthly_inr=Decimal('999'), student_limit=None),
]
for p in plans:
    SubscriptionPlan.objects.update_or_create(code=p['code'], defaults=p)
"""


# ─────────────────────────────────────────────────────────────────────────────
# API VIEWS
# ─────────────────────────────────────────────────────────────────────────────

class WalletSerializer(serializers.Serializer):
    balance                   = serializers.DecimalField(max_digits=10, decimal_places=2)
    welcome_bonus_remaining   = serializers.DecimalField(max_digits=10, decimal_places=2)
    welcome_bonus_expires_on  = serializers.DateField(allow_null=True)
    welcome_bonus_used        = serializers.BooleanField()
    referral_code             = serializers.CharField()
    referral_balance          = serializers.DecimalField(max_digits=10, decimal_places=2)
    referral_earnings_this_month = serializers.DecimalField(max_digits=10, decimal_places=2)


class WalletView(APIView):
    """
    GET /api/wallet/
    Returns the org's wallet balance, welcome bonus status, and referral info.
    """
    permission_classes = [IsBranchAdmin]

    def get(self, request):
        org  = request.user.memberships.filter(status="ACTIVE").first().organisation
        wallet, _ = OrgWallet.objects.get_or_create(organisation=org)

        # Calculate referral earnings this month
        this_month_start = date.today().replace(day=1)
        monthly = ReferralEntry.objects.filter(
            referrer_wallet=wallet,
            status="REWARDED",
            rewarded_at__date__gte=this_month_start,
        ).aggregate(total=models.Sum("reward_amount"))["total"] or Decimal("0")

        data = {
            "balance": wallet.total_balance,
            "welcome_bonus_remaining": wallet.welcome_bonus_remaining,
            "welcome_bonus_expires_on": wallet.welcome_bonus_expires_on,
            "welcome_bonus_used": wallet.welcome_bonus_used,
            "referral_code": wallet.referral_code,
            "referral_balance": wallet.referral_balance,
            "referral_earnings_this_month": monthly,
        }
        return Response(WalletSerializer(data).data)


class ReferralInfoView(APIView):
    """
    GET /api/referral/
    Full referral history and stats.
    """
    permission_classes = [IsBranchAdmin]

    def get(self, request):
        org    = request.user.memberships.filter(status="ACTIVE").first().organisation
        wallet, _ = OrgWallet.objects.get_or_create(organisation=org)

        entries = ReferralEntry.objects.filter(referrer_wallet=wallet).select_related("referred_org")
        paid    = entries.filter(status="REWARDED").count()
        total   = entries.count()
        earned  = entries.filter(status="REWARDED").aggregate(total=models.Sum("reward_amount"))["total"] or 0

        return Response({
            "referral_code": wallet.referral_code,
            "referral_link": f"https://app.coachmaster.in/signup?ref={wallet.referral_code}",
            "total_referrals": total,
            "paid_referrals": paid,
            "total_earned": earned,
            "pending_balance": wallet.referral_balance,
            "entries": [
                {
                    "org_name": e.referred_org.name,
                    "joined_at": e.created_at,
                    "status": e.status,
                    "reward": e.reward_amount if e.status == "REWARDED" else 0,
                }
                for e in entries
            ],
        })


class SubscriptionWithWalletView(APIView):
    """
    POST /api/subscription/subscribe/
    Subscribe or upgrade a plan, applying wallet balance as discount.
    Body: { plan_code: str, apply_wallet: bool }
    """
    permission_classes = [IsBranchAdmin]

    def post(self, request):
        plan_code   = request.data.get("plan_code")
        apply_wallet= request.data.get("apply_wallet", True)

        org = request.user.memberships.filter(status="ACTIVE").first().organisation

        try:
            plan = SubscriptionPlan.objects.get(code=plan_code, is_public=True)
        except SubscriptionPlan.DoesNotExist:
            return Response({"detail": "Invalid plan."}, status=400)

        wallet, _ = OrgWallet.objects.get_or_create(organisation=org)

        price = plan.price_monthly_inr
        discount = Decimal("0")

        if apply_wallet and wallet.total_balance > 0:
            discount = wallet.use_wallet_balance(price)
            price   -= discount

        with transaction.atomic():
            sub, _ = OrganisationSubscription.objects.get_or_create(organisation=org)
            sub.plan       = plan
            sub.status     = "ACTIVE" if price == 0 else "ACTIVE"
            sub.started_on = date.today()
            sub.expires_on = date.today() + timedelta(days=30)
            sub.save()

        return Response({
            "plan": plan.name,
            "original_price": plan.price_monthly_inr,
            "wallet_discount": discount,
            "final_price": price,
            "expires_on": sub.expires_on,
            "message": f"Subscribed to {plan.name}. Wallet saved ₹{discount}." if discount > 0 else f"Subscribed to {plan.name}.",
        })
