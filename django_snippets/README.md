# Django Backend Snippets

These snippets extend the existing CoachMaster Django backend.

## Files

### `referral_wallet_views.py`
Implements:
- **OrgWallet** model — per-org wallet with welcome bonus + referral earnings
- **ReferralEntry** model — tracks each referral and reward status
- **WalletView** — `GET /api/wallet/`
- **ReferralInfoView** — `GET /api/referral/`
- **SubscriptionWithWalletView** — `POST /api/subscription/subscribe/`

## Business Rules Implemented

| Rule | Detail |
|------|--------|
| Free tier | 0–49 students: ₹0/month (plan code: `FREE`) |
| Starter    | 50–100 students: ₹299/month |
| Growth     | 101–200 students: ₹499/month |
| Pro        | 201–300 students: ₹599/month |
| Enterprise | 300+ students: ₹999/month |
| Welcome Bonus | ₹100 credited on signup, valid 6 months |
| Referral Free Month | Referred user gets +30 days free trial |
| Referral Reward | Referrer earns ₹100 when referred org pays first paid month |

## How to Add These to Your Project

### Step 1: Add models to `billing/models.py`
Copy the `OrgWallet` and `ReferralEntry` model classes.

### Step 2: Create migration
```bash
python manage.py makemigrations billing
python manage.py migrate
```

### Step 3: Add to `billing/api/views.py`
Copy `WalletView`, `ReferralInfoView`, `SubscriptionWithWalletView`.

### Step 4: Register URLs in `apps/api/urls.py`
```python
from apps.billing.api.views import WalletView, ReferralInfoView, SubscriptionWithWalletView
path("wallet/",                   WalletView.as_view(),                  name="wallet"),
path("referral/",                 ReferralInfoView.as_view(),             name="referral-info"),
path("subscription/subscribe/",   SubscriptionWithWalletView.as_view(),   name="subscription-subscribe"),
```

### Step 5: Wire signals in `billing/apps.py`
```python
def ready(self):
    from django.db.models.signals import post_save
    from apps.orgs.models import Organisation
    from apps.billing.signals import on_org_created, on_subscription_activated
    post_save.connect(on_org_created, sender=Organisation)
```

### Step 6: Seed plan data
Run the management command snippet shown in the file to create all 5 pricing tiers.

### Step 7: Update OrgSignupSerializer
Add `referral_code` field as shown in the snippet to handle referral on signup.
