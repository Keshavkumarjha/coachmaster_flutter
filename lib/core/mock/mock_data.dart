// lib/core/mock/mock_data.dart
// Realistic demo data — used when AppConstants.useMockData == true
// Flip useMockData=false in app_constants.dart once your backend is ready.

import 'package:flutter/material.dart';
import '../../features/auth/data/models/auth_models.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../../features/students/presentation/controllers/students_controller.dart';
import '../../features/subscription/data/models/subscription_models.dart';
// FullSubscriptionState lives in subscription_models.dart — no circular import

// ── Auth ──────────────────────────────────────────────────────────────────────
class MockAuth {
  static bool validate(String mobile, String password) {
    const accounts = {
      '9999999999': 'Demo@1234',
      '9876543210': 'Test@1234',
      '0000000000': 'password',
    };
    return accounts[mobile] == password;
  }

  static AuthResponse fakeResponse(String mobile) => AuthResponse(
        access: 'mock_access_${DateTime.now().millisecondsSinceEpoch}',
        refresh: 'mock_refresh_token',
        user: UserProfile(
            id: 1, mobile: mobile, fullName: 'Demo Admin', email: 'admin@demo.in'),
        memberships: const [
          MembershipInfo(
            id: 1, role: 'ORG_OWNER', status: 'ACTIVE',
            organisation: OrganisationInfo(
              id: 1, publicId: 'DEMO001', name: 'Brilliant Minds Academy',
              slug: 'brilliant-minds', ownerName: 'Demo Admin', status: 'ACTIVE',
            ),
          ),
        ],
        organisation: const OrganisationInfo(
          id: 1, publicId: 'DEMO001', name: 'Brilliant Minds Academy',
          slug: 'brilliant-minds', ownerName: 'Demo Admin', status: 'ACTIVE',
        ),
      );
}

// ── Dashboard ─────────────────────────────────────────────────────────────────
class MockDashboard {
  static DashboardData get data => DashboardData(
        studentCount: 124,
        teacherCount: 14,
        batchCount: 9,
        attendancePct: 87,
        monthlyRevenue: 184500,
        dueFees: 32000,
        planName: 'Growth',
        isFree: false,
        isTrial: false,
        trialDaysLeft: 0,
        studentLimit: 200,
        isNearLimit: false,
        recentActivities: [
          ActivityItem(
              title: 'New Student Enrolled',
              subtitle: 'Aarav Shah joined Science Batch A',
              timeAgo: '2 min ago',
              icon: Icons.person_add,
              color: const Color(0xFF4F46E5)),
          ActivityItem(
              title: 'Fee Payment Received',
              subtitle: '₹3,500 from Priya Mehta (June)',
              timeAgo: '18 min ago',
              icon: Icons.payment,
              color: const Color(0xFF10B981)),
          ActivityItem(
              title: 'Attendance Marked',
              subtitle: 'Maths Batch — 28/30 present',
              timeAgo: '1 hr ago',
              icon: Icons.fact_check,
              color: const Color(0xFF06B6D4)),
          ActivityItem(
              title: 'Study Material Uploaded',
              subtitle: 'Physics Ch-7 PDF by Ravi Sir',
              timeAgo: '3 hr ago',
              icon: Icons.upload_file,
              color: const Color(0xFF7C3AED)),
          ActivityItem(
              title: 'Fee Payment Received',
              subtitle: '₹4,000 from Rahul Verma',
              timeAgo: '5 hr ago',
              icon: Icons.payment,
              color: const Color(0xFF10B981)),
        ],
      );
}

// ── Students ──────────────────────────────────────────────────────────────────
class MockStudents {
  static final List<StudentSummary> _all = List.generate(42, (i) {
    const names = [
      'Aarav Shah', 'Priya Mehta', 'Rahul Verma', 'Sneha Patel', 'Arjun Singh',
      'Kavya Nair', 'Rohan Gupta', 'Isha Sharma', 'Vivek Rao', 'Pooja Joshi',
      'Kiran Desai', 'Neha Kumar', 'Aditya Mishra', 'Divya Pillai', 'Suraj Yadav',
      'Ananya Sinha', 'Manish Tiwari', 'Riya Agarwal', 'Saurav Das', 'Tanya Malhotra',
      'Nikhil Pandey', 'Simran Kaur', 'Dev Bhatt', 'Nandini Jain', 'Ayush Saxena',
      'Pallavi Reddy', 'Varun Shetty', 'Meera Bose', 'Kunal Rawat', 'Swati Kapoor',
      'Harsh Chandra', 'Deepa Iyer', 'Akash Banerjee', 'Geeta Choudhary',
      'Ritesh Thakur', 'Anu Varma', 'Siddharth Negi', 'Smita Ghosh',
      'Pankaj Dubey', 'Rekha Srivastava', 'Gaurav Tripathi', 'Nisha Pathak',
    ];
    const batches  = ['Science A', 'Maths B', 'English A', 'Science B', 'Commerce A'];
    const statuses = ['ACTIVE', 'ACTIVE', 'ACTIVE', 'ACTIVE', 'INACTIVE'];
    return StudentSummary(
      id: i + 1,
      fullName: names[i % names.length],
      mobile: '98${(10000000 + i * 7919) % 90000000}',
      rollNo: 'R${(i + 1).toString().padLeft(3, '0')}',
      batchName: batches[i % batches.length],
      status: statuses[i % statuses.length],
      attendancePct: 60.0 + (i * 13 % 40),
    );
  });

  static List<StudentSummary> query(String q, String? batch,
      {int page = 1, int size = 20}) {
    var list = _all;
    if (q.isNotEmpty) {
      final lower = q.toLowerCase();
      list = list
          .where((s) =>
              s.fullName.toLowerCase().contains(lower) ||
              s.mobile.contains(q))
          .toList();
    }
    if (batch != null) list = list.where((s) => s.batchName == batch).toList();
    final start = (page - 1) * size;
    if (start >= list.length) return [];
    return list.sublist(start, (start + size).clamp(0, list.length));
  }

  static int count(String q, String? batch) {
    var list = _all;
    if (q.isNotEmpty) {
      final lower = q.toLowerCase();
      list = list
          .where((s) =>
              s.fullName.toLowerCase().contains(lower) ||
              s.mobile.contains(q))
          .toList();
    }
    if (batch != null) list = list.where((s) => s.batchName == batch).toList();
    return list.length;
  }

  static List<String> get batches =>
      (_all.map((s) => s.batchName ?? '').where((b) => b.isNotEmpty).toSet().toList()
        ..sort());
}

// ── Subscription ──────────────────────────────────────────────────────────────
class MockSubscription {
  static FullSubscriptionState get state {
    final plan = SubscriptionPlanResponse(
      code: 'GROWTH', name: 'Growth', priceMonthlyInr: 499,
      studentLimit: 200, branchLimit: 5, teacherLimit: 30,
    );
    return FullSubscriptionState(
      detail: SubscriptionDetail(
        status: 'ACTIVE', plan: plan, planCode: 'GROWTH',
        startedOn: '2025-01-01', expiresOn: '2025-07-01',
        daysRemaining: 45, parentLoginAddon: false, dedicatedUserSlots: 0,
      ),
      usage: const SubscriptionUsage(
        studentCount: 124, studentLimit: 200,
        teacherCount: 14, teacherLimit: 30,
        branchCount: 2, branchLimit: 5,
      ),
      credits: CreditBalance(
        balance: 100, welcomeBonusAmount: 100,
        welcomeBonusExpiresOn: '2025-12-31',
        welcomeBonusUsed: false, referralEarned: 0,
        referralCount: 0, referralCode: 'CM3X9A7B',
      ),
      referral: ReferralInfo(
        referralCode: 'CM3X9A7B',
        referralLink: 'https://coachmaster.in/signup?ref=CM3X9A7B',
        totalReferrals: 2, paidReferrals: 1, totalEarned: 100,
        pendingBalance: 100,
        entries: const [
          ReferralEntry(orgName: 'Star Academy', joinedAt: '2025-05-01',
              status: 'REWARDED', reward: 100),
          ReferralEntry(orgName: 'Apex Coaching', joinedAt: '2025-06-10',
              status: 'PENDING', reward: 0),
        ],
      ),
    );
  }
}
