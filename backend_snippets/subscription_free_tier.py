# ══════════════════════════════════════════════════════════════════════════════
# DJANGO DRF SNIPPET — Updated Subscription with FREE tier
# Append/modify apps/subscription/api/views.py
# ══════════════════════════════════════════════════════════════════════════════

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.utils import timezone
from apps.billing.models import OrganisationSubscription, SubscriptionPlan


class SubscriptionDetailView(APIView):
    """GET /api/v1/subscription/"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        membership = request.user.memberships.filter(status="ACTIVE").first()
        if not membership:
            return Response({"detail": "No active org"}, status=403)

        org = membership.organisation
        try:
            sub = OrganisationSubscription.objects.select_related("plan").get(organisation=org)
        except OrganisationSubscription.DoesNotExist:
            # Auto-create trial on first access
            plan = SubscriptionPlan.objects.get(code="FREE")
            from datetime import timedelta
            sub = OrganisationSubscription.objects.create(
                organisation=org,
                plan=plan,
                status="TRIAL",
                trial_ends_on=timezone.localdate() + timedelta(days=30),
            )

        # Build subscription warning if applicable
        warning = None
        student_count = org.memberships.filter(role="STUDENT", status="ACTIVE").count()
        plan_limit = sub.plan.student_limit

        if plan_limit and student_count >= int(plan_limit * 0.9):
            warning = f"You are approaching your plan limit ({student_count}/{plan_limit} students). Upgrade soon."

        if sub.status == "TRIAL" and sub.trial_ends_on:
            days_left = (sub.trial_ends_on - timezone.localdate()).days
            if days_left <= 7:
                warning = f"Trial ends in {days_left} days. Upgrade to keep access."

        return Response({
            "id": sub.id,
            "plan_code": sub.plan.code,
            "plan_name": sub.plan.name,
            "price_monthly": float(sub.plan.price_monthly_inr),
            "status": sub.status,
            "started_on": sub.started_on.isoformat(),
            "expires_on": sub.expires_on.isoformat() if sub.expires_on else None,
            "trial_ends_on": sub.trial_ends_on.isoformat() if sub.trial_ends_on else None,
            "parent_login_addon": getattr(sub, "parent_login_addon", False),
            "dedicated_user_slots": getattr(sub, "dedicated_user_slots", 0),
            "student_count": student_count,
            "student_limit": plan_limit,
            "subscription_warning": warning,
        })


class SubscriptionPlanListView(APIView):
    """GET /api/v1/subscription/plans/"""
    permission_classes = [IsAuthenticated]

    PLAN_OVERRIDES = {
        # Inject FREE tier info
        "FREE": {"min": 0, "max": 50, "always_free": True},
        "STARTER": {"min": 1, "max": 100, "always_free": False},
        "GROWTH": {"min": 101, "max": 200, "always_free": False},
        "PRO": {"min": 201, "max": 300, "always_free": False},
        "ENTERPRISE": {"min": 301, "max": None, "always_free": False},
    }

    def get(self, request):
        plans = SubscriptionPlan.objects.filter(is_public=True).order_by("price_monthly_inr")
        data = []
        for plan in plans:
            override = self.PLAN_OVERRIDES.get(plan.code, {})
            data.append({
                "code": plan.code,
                "name": plan.name,
                "price_monthly_inr": float(plan.price_monthly_inr),
                "student_limit": plan.student_limit,
                "branch_limit": plan.branch_limit,
                "teacher_limit": plan.teacher_limit,
                "feature_whatsapp_marketing": plan.feature_whatsapp_marketing,
                "feature_id_cards": plan.feature_id_cards,
                "feature_tests": plan.feature_tests,
                "feature_geo_attendance": plan.feature_geo_attendance,
                "student_min": override.get("min"),
                "student_max": override.get("max"),
                "is_always_free": override.get("always_free", False),
            })
        return Response(data)


class SubscriptionUsageView(APIView):
    """GET /api/v1/subscription/usage/"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        membership = request.user.memberships.filter(status="ACTIVE").first()
        if not membership:
            return Response({"detail": "No active org"}, status=403)

        org = membership.organisation
        sub = OrganisationSubscription.objects.select_related("plan").filter(organisation=org).first()

        return Response({
            "student_count": org.memberships.filter(role="STUDENT", status="ACTIVE").count(),
            "teacher_count": org.memberships.filter(role="TEACHER", status="ACTIVE").count(),
            "staff_count": org.memberships.filter(role="STAFF", status="ACTIVE").count(),
            "branch_count": org.branches.filter(status="ACTIVE").count(),
            "student_limit": sub.plan.student_limit if sub else None,
            "teacher_limit": sub.plan.teacher_limit if sub else None,
            "branch_limit": sub.plan.branch_limit if sub else None,
        })


# ─── Migration snippet: ensure FREE plan exists ───────────────────────────────
"""
Run this management command or data migration to seed the FREE plan:

from apps.billing.models import SubscriptionPlan
SubscriptionPlan.objects.get_or_create(
    code="FREE",
    defaults={
        "name": "Free",
        "price_monthly_inr": 0,
        "student_limit": 50,
        "branch_limit": 1,
        "teacher_limit": 5,
        "feature_whatsapp_marketing": False,
        "feature_id_cards": True,
        "feature_reviews": True,
        "feature_tests": False,
        "feature_geo_attendance": False,
        "is_public": True,
    }
)
"""
