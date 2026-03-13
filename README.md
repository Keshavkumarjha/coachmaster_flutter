# CoachMaster — Flutter SaaS App

Multi-tenant Coaching Institute Management Platform built with Flutter + Riverpod.

## Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Chrome (fastest for development)
flutter run -d chrome

# 3. Run on Android
flutter run -d android

# 4. Run on iOS (Mac only)
flutter run -d ios
```

## Demo Login (Mock Mode)

| Mobile | Password | Role |
|--------|----------|------|
| 9999999999 | Demo@1234 | Institute Owner |
| 9876543210 | Test@1234 | Institute Owner |

## Architecture

```
lib/
├── core/
│   ├── constants/     # App constants, pricing tiers, API endpoints
│   ├── mock/          # Mock data for demo mode (no backend needed)
│   ├── network/       # Dio API client with typed error handling
│   ├── rbac/          # Role-based access control
│   ├── router/        # GoRouter with auth guards
│   └── theme/         # AppColors, AppTheme (light/dark)
├── features/
│   ├── auth/          # Login, signup, JWT token management
│   ├── dashboard/     # Admin dashboard with stats
│   ├── students/      # Student list with search/filter
│   ├── subscription/  # Plans, wallet, referral
│   ├── teachers/      # Teacher management
│   ├── attendance/    # Attendance tracking
│   ├── payments/      # Fee management
│   ├── materials/     # Study materials
│   ├── analytics/     # Reports & charts
│   ├── notifications/ # Announcements
│   ├── settings/      # App settings
│   └── profile/       # User profile
└── shared/
    └── widgets/       # Reusable: ErrorView, StatCard, LoadingSkeleton, etc.
```

## Pricing Tiers

| Plan | Students | Price |
|------|----------|-------|
| Free | 0–49 | ₹0/mo forever |
| Starter | 50–100 | ₹299/mo |
| Growth | 101–200 | ₹499/mo |
| Pro | 201–300 | ₹599/mo |
| Enterprise | 300+ | ₹999/mo |

**Promotions:**
- ₹100 welcome bonus on signup (valid 6 months)
- Refer an institute → they get 1 free month, you earn ₹100 after their first paid month

## Switch to Real Backend

In `lib/core/constants/app_constants.dart`:
```dart
static const bool useMockData = false;       // ← flip this
static const String baseUrl = 'https://YOUR_API_URL/api';  // ← set this
```

## Run Tests

```bash
flutter test test/unit/pricing_test.dart
flutter test test/unit/rbac_test.dart
```
