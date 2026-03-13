# ══════════════════════════════════════════════════════════════════════════════
# DJANGO DRF SNIPPET — Referral System + Credits
# Append to apps/billing/ or create a new apps/credits/ app
# ══════════════════════════════════════════════════════════════════════════════
#
# NEW BUSINESS RULES (as requested):
#
#  1. FREE tier for ≤50 students (always free, no expiry)
#  2. 30-day free trial on new org signup
#  3. Welcome bonus: ₹100 credit on first login, valid 6 months,
#     usable on first paid month only
#  4. Referral: earn ₹100 after referred org completes first PAID month
#
# ══════════════════════════════════════════════════════════════════════════════

# ─── models.py additions ─────────────────────────────────────────────────────

from __future__ import annotations
from decimal import Decimal
from django.conf import settings
from django.db import models
from django.utils import timezone
from datetime import timedelta
import uuid

from apps.common.models import TimeStampedModel


def gen_referral_code() -> str:
    """Generates a 8-char unique referral code."""
    import random, string
    chars = string.ascii_uppercase + string.digits
    return "".join(random.choice(chars) for _ in range(8))


class OrgReferral(TimeStampedModel):
    """
    Referral link between two organisations.
    referrer = the org that shared the code
    referee  = the org that registered using the code
    """
    referrer = models.ForeignKey(
        "orgs.Organisation", on_delete=models.CASCADE, related_name="referrals_made"
    )
    referee = models.ForeignKey(
        "orgs.Organisation", on_delete=models.CASCADE, related_name="referred_by", null=True
    )
    referral_code = models.CharField(max_length=12, unique=True, db_index=True)

    class ReferralStatus(models.TextChoices):
        PENDING   = "PENDING",   "Pending"       # referee signed up, not yet paid
        COMPLETED = "COMPLETED", "Completed"     # referee completed first paid month → bonus credited
        EXPIRED   = "EXPIRED",   "Expired"

    status = models.CharField(
        max_length=12, choices=ReferralStatus.choices,
        default=ReferralStatus.PENDING, db_index=True
    )
    bonus_amount = models.DecimalField(max_digits=10, decimal_places=2, default=Decimal("100.00"))
    bonus_credited_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "billing_org_referral"
        indexes = [
            models.Index(fields=["referral_code"]),
            models.Index(fields=["referrer", "status"]),
        ]


class CreditTxnType(models.TextChoices):
    WELCOME_BONUS    = "WELCOME_BONUS",    "Welcome Bonus"
    REFERRAL_EARNED  = "REFERRAL_EARNED",  "Referral Earned"
    SUBSCRIPTION_USE = "SUBSCRIPTION_USE", "Subscription Usage"
    ADMIN_ADJUSTMENT = "ADMIN_ADJUSTMENT", "Admin Adjustment"


class OrgCreditLedger(TimeStampedModel):
    """
    Credit wallet per organisation.
    All credits debited/credited here.
    """
    organisation = models.ForeignKey(
        "orgs.Organisation", on_delete=models.CASCADE, related_name="credit_transactions"
    )
    txn_type = models.CharField(max_length=24, choices=CreditTxnType.choices)
    amount = models.DecimalField(max_digits=10, decimal_places=2)  # positive=credit, negative=debit

    description = models.CharField(max_length=200, blank=True)
    expires_on = models.DateField(null=True, blank=True)  # for welcome bonus
    is_used = models.BooleanField(default=False, db_index=True)  # for welcome bonus

    referral = models.ForeignKey(
        OrgReferral, null=True, blank=True, on_delete=models.SET_NULL
    )

    class Meta:
        db_table = "billing_org_credit_ledger"
        indexes = [
            models.Index(fields=["organisation", "txn_type"]),
            models.Index(fields=["organisation", "is_used", "expires_on"]),
        ]

    @classmethod
    def get_balance(cls, org) -> Decimal:
        from django.db.models import Sum
        result = cls.objects.filter(
            organisation=org,
            is_used=False,
        ).filter(
            models.Q(expires_on__isnull=True) | models.Q(expires_on__gte=timezone.localdate())
        ).aggregate(total=Sum("amount"))
        return result["total"] or Decimal("0.00")


# ─── services.py ─────────────────────────────────────────────────────────────

class ReferralService:
    WELCOME_BONUS_AMOUNT = Decimal("100.00")
    WELCOME_BONUS_VALIDITY_MONTHS = 6
    REFERRAL_BONUS_AMOUNT = Decimal("100.00")
    FREE_STUDENT_LIMIT = 50
    TRIAL_DAYS = 30

    @classmethod
    def get_or_create_referral_code(cls, org) -> str:
        """Get or generate the referral code for an org."""
        existing = OrgReferral.objects.filter(referrer=org).first()
        if existing:
            return existing.referral_code
        code = gen_referral_code()
        while OrgReferral.objects.filter(referral_code=code).exists():
            code = gen_referral_code()
        OrgReferral.objects.create(referrer=org, referral_code=code)
        return code

    @classmethod
    def register_referral(cls, referee_org, referral_code: str):
        """Called on org signup if a referral code was provided."""
        try:
            ref = OrgReferral.objects.get(referral_code=referral_code)
            # Create referee entry
            OrgReferral.objects.create(
                referrer=ref.referrer,
                referee=referee_org,
                referral_code=referral_code,
            )
        except OrgReferral.DoesNotExist:
            pass  # invalid code, ignore silently

    @classmethod
    def credit_welcome_bonus(cls, org):
        """
        Credit ₹100 welcome bonus to a new org on first login.
        Valid for 6 months. Usable only on first paid month.
        """
        # Only once per org
        already = OrgCreditLedger.objects.filter(
            organisation=org, txn_type=CreditTxnType.WELCOME_BONUS
        ).exists()
        if already:
            return

        expires = timezone.localdate() + timedelta(days=cls.WELCOME_BONUS_VALIDITY_MONTHS * 30)
        OrgCreditLedger.objects.create(
            organisation=org,
            txn_type=CreditTxnType.WELCOME_BONUS,
            amount=cls.WELCOME_BONUS_AMOUNT,
            description="Welcome bonus — valid on first paid month",
            expires_on=expires,
        )

    @classmethod
    def complete_referral_bonus(cls, referee_org):
        """
        Called after referee org completes their first PAID subscription month.
        Credits ₹100 to the referrer.
        """
        referral = OrgReferral.objects.filter(
            referee=referee_org, status=OrgReferral.ReferralStatus.PENDING
        ).select_related("referrer").first()

        if not referral:
            return

        OrgCreditLedger.objects.create(
            organisation=referral.referrer,
            txn_type=CreditTxnType.REFERRAL_EARNED,
            amount=cls.REFERRAL_BONUS_AMOUNT,
            description=f"Referral bonus — {referee_org.name} subscribed",
            referral=referral,
        )
        referral.status = OrgReferral.ReferralStatus.COMPLETED
        referral.bonus_credited_at = timezone.now()
        referral.save(update_fields=["status", "bonus_credited_at"])

    @classmethod
    def apply_credit_to_subscription(cls, org, subscription) -> Decimal:
        """
        Apply available credit to the first paid month.
        Returns the discount applied.
        """
        balance = OrgCreditLedger.get_balance(org)
        if balance <= 0:
            return Decimal("0.00")

        discount = min(balance, Decimal(str(subscription.plan.price_monthly_inr)))

        # Mark welcome bonus as used
        welcome = OrgCreditLedger.objects.filter(
            organisation=org,
            txn_type=CreditTxnType.WELCOME_BONUS,
            is_used=False,
            expires_on__gte=timezone.localdate(),
        ).first()
        if welcome:
            welcome.is_used = True
            welcome.save(update_fields=["is_used"])

        # Record debit
        OrgCreditLedger.objects.create(
            organisation=org,
            txn_type=CreditTxnType.SUBSCRIPTION_USE,
            amount=-discount,
            description=f"Credit applied to {subscription.plan.name} plan",
        )
        return discount


# ─── views.py (DRF API views) ─────────────────────────────────────────────────

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework import status as http_status


class ReferralInfoView(APIView):
    """GET /api/v1/referral/"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        org = request.user.memberships.filter(status="ACTIVE").first()
        if not org:
            return Response({"detail": "No active membership"}, status=403)

        org_obj = org.organisation
        code = ReferralService.get_or_create_referral_code(org_obj)
        referrals = OrgReferral.objects.filter(
            referrer=org_obj, referee__isnull=False
        ).select_related("referee")

        return Response({
            "referral_code": code,
            "referral_link": f"https://app.coachmaster.in/signup?ref={code}",
            "total_referrals": referrals.count(),
            "successful_referrals": referrals.filter(status="COMPLETED").count(),
            "total_earned": float(
                sum(r.bonus_amount for r in referrals.filter(status="COMPLETED"))
            ),
            "referrals": [
                {
                    "org_name": r.referee.name,
                    "status": r.status,
                    "joined_on": r.created_at.date().isoformat(),
                    "subscribed_on": r.bonus_credited_at.date().isoformat()
                    if r.bonus_credited_at else None,
                    "earned_amount": float(r.bonus_amount) if r.status == "COMPLETED" else 0,
                }
                for r in referrals
            ],
        })


class CreditBalanceView(APIView):
    """GET /api/v1/credits/"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        membership = request.user.memberships.filter(status="ACTIVE").first()
        if not membership:
            return Response({"detail": "No active membership"}, status=403)

        org = membership.organisation
        balance = OrgCreditLedger.get_balance(org)

        welcome = OrgCreditLedger.objects.filter(
            organisation=org,
            txn_type=CreditTxnType.WELCOME_BONUS,
            is_used=False,
        ).first()

        from django.db.models import Sum
        referral_earned = OrgCreditLedger.objects.filter(
            organisation=org,
            txn_type=CreditTxnType.REFERRAL_EARNED,
        ).aggregate(total=Sum("amount"))["total"] or 0

        return Response({
            "balance": float(balance),
            "has_welcome_bonus": welcome is not None,
            "welcome_bonus_expires_on": welcome.expires_on.isoformat() if welcome else None,
            "welcome_bonus_amount": float(welcome.amount) if welcome else 0,
            "referral_count": OrgCreditLedger.objects.filter(
                organisation=org, txn_type=CreditTxnType.REFERRAL_EARNED
            ).count(),
            "referral_earned": float(referral_earned),
        })


class ClaimWelcomeBonusView(APIView):
    """POST /api/v1/credits/welcome-bonus/"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        membership = request.user.memberships.filter(status="ACTIVE").first()
        if not membership:
            return Response({"detail": "No active membership"}, status=403)
        ReferralService.credit_welcome_bonus(membership.organisation)
        return Response({"detail": "Welcome bonus applied."})


# ─── subscription upgrade with FREE tier ──────────────────────────────────────

class SubscriptionUpgradeView(APIView):
    """
    POST /api/v1/subscription/upgrade/
    Body: { "plan_code": "STARTER", "apply_welcome_bonus": true }
    """
    permission_classes = [IsAuthenticated]

    FREE_PLANS = {
        "FREE": {"price": 0, "student_limit": 50},
        "STARTER": {"price": 299, "student_limit": 100},
        "GROWTH": {"price": 499, "student_limit": 200},
        "PRO": {"price": 599, "student_limit": 300},
        "ENTERPRISE": {"price": 999, "student_limit": None},
    }

    def post(self, request):
        from apps.billing.models import (
            OrganisationSubscription, SubscriptionPlan, SubscriptionStatus
        )
        membership = request.user.memberships.filter(status="ACTIVE").first()
        if not membership:
            return Response({"detail": "Forbidden"}, status=403)

        plan_code = request.data.get("plan_code")
        apply_bonus = request.data.get("apply_welcome_bonus", False)

        try:
            plan = SubscriptionPlan.objects.get(code=plan_code)
        except SubscriptionPlan.DoesNotExist:
            return Response({"detail": "Invalid plan"}, status=400)

        org = membership.organisation
        sub, _ = OrganisationSubscription.objects.get_or_create(organisation=org)

        # Determine if this is first paid month
        is_first_paid = sub.status in (SubscriptionStatus.TRIAL, "FREE")

        if plan_code == "FREE":
            sub.plan = plan
            sub.status = SubscriptionStatus.ACTIVE
            sub.save()
            return Response({"detail": "Downgraded to Free plan."})

        discount = Decimal("0.00")
        if apply_bonus and is_first_paid:
            discount = ReferralService.apply_credit_to_subscription(org, sub)

        # Mark trial ended, now active
        sub.plan = plan
        sub.status = SubscriptionStatus.ACTIVE
        sub.started_on = timezone.localdate()
        from dateutil.relativedelta import relativedelta
        sub.expires_on = timezone.localdate() + relativedelta(months=1)
        sub.save()

        # Trigger referral bonus if applicable
        if is_first_paid:
            ReferralService.complete_referral_bonus(org)

        return Response({
            "detail": f"Upgraded to {plan.name}.",
            "discount_applied": float(discount),
            "net_payable": float(plan.price_monthly_inr - discount),
        })


# ─── urls.py additions ────────────────────────────────────────────────────────
"""
Add to apps/api/urls.py:

    path("referral/",                 ReferralInfoView.as_view(),       name="referral"),
    path("credits/",                  CreditBalanceView.as_view(),      name="credits"),
    path("credits/welcome-bonus/",    ClaimWelcomeBonusView.as_view(),  name="welcome-bonus"),
    path("subscription/upgrade/",     SubscriptionUpgradeView.as_view(), name="subscription-upgrade"),
"""


# ─── Signal: auto credit welcome bonus on first login ─────────────────────────
"""
Add to apps/accounts/signals.py:

from django.db.models.signals import post_save
from django.dispatch import receiver
from apps.accounts.models import OrgMembership
from apps.billing.referral_and_credits import ReferralService

@receiver(post_save, sender=OrgMembership)
def handle_membership_active(sender, instance, created, **kwargs):
    if created and instance.status == "ACTIVE" and instance.role in ("ORG_OWNER", "ORG_ADMIN"):
        # Credit welcome bonus on first active membership
        ReferralService.credit_welcome_bonus(instance.organisation)
"""
