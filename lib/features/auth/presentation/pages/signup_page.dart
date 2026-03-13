// lib/features/auth/presentation/pages/signup_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/constants/pricing_constants.dart';
import '../controllers/auth_controller.dart';

class SignupPage extends ConsumerStatefulWidget {
  final String? referralCode;
  const SignupPage({super.key, this.referralCode});
  @override ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _form      = GlobalKey<FormState>();
  final _orgName   = TextEditingController();
  final _ownerName = TextEditingController();
  final _mobile    = TextEditingController();
  final _pass      = TextEditingController();
  final _refCode   = TextEditingController();
  bool _obscure    = true;
  bool _loading    = false;
  bool _agreed     = false;

  @override
  void initState() {
    super.initState();
    if (widget.referralCode != null) _refCode.text = widget.referralCode!;
  }

  @override
  void dispose() {
    _orgName.dispose(); _ownerName.dispose();
    _mobile.dispose(); _pass.dispose(); _refCode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please accept the Terms & Conditions'),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() => _loading = true);
    await ref.read(authControllerProvider.notifier).orgSignup(
      orgName: _orgName.text.trim(),
      ownerName: _ownerName.text.trim(),
      mobile: _mobile.text.trim(),
      password: _pass.text,
      referralCode: _refCode.text.trim().isEmpty ? null : _refCode.text.trim(),
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool?>>(authControllerProvider, (_, next) {
      next.whenOrNull(
        error: (e, _) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(SnackBar(
              content: Row(children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(e.toString())),
              ]),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ));
        },
        data: (v) { if (v == true) context.go('/dashboard'); },
      );
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
        title: const Text('Create Institute Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Welcome bonus banner ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF0891B2)]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.card_giftcard, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('🎁 ₹100 Welcome Bonus',
                      style: TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    'Auto-credited on signup · valid ${PricingConstants.welcomeBonusValidityMonths} months',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ])),
              ]),
            ),

            const SizedBox(height: 12),

            // ── Free tier pill ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: const Row(children: [
                Icon(Icons.verified_rounded, color: AppColors.success, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Up to 49 students — FREE forever. No credit card.',
                      style: TextStyle(color: AppColors.success,
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ]),
            ),

            // ── Referral code banner ───────────────────────────────────────
            if (widget.referralCode != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.redeem, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    'Referral code ${widget.referralCode} applied! '
                    'You get ${PricingConstants.referralFreeMonths} free month.',
                    style: const TextStyle(
                        color: AppColors.primary, fontSize: 13,
                        fontWeight: FontWeight.w500),
                  )),
                ]),
              ),
            ],

            const SizedBox(height: 28),
            Text('Institute Details',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),

            Form(
              key: _form,
              child: Column(children: [
                TextFormField(
                  controller: _orgName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Institute Name *',
                    hintText: 'e.g. Brilliant Minds Academy',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  validator: (v) => Validators.required(v, 'Institute name'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _ownerName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Your Full Name *',
                    hintText: 'e.g. Rahul Sharma',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => Validators.required(v, 'Owner name'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number *',
                    hintText: '10-digit number',
                    prefixIcon: Icon(Icons.phone_android_outlined),
                  ),
                  validator: Validators.mobile,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _pass,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Password *',
                    hintText: 'Min 8 characters',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _refCode,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Referral Code (optional)',
                    hintText: 'Enter referral code if you have one',
                    prefixIcon: Icon(Icons.card_giftcard_outlined),
                  ),
                ),

                // ── T&C checkbox ─────────────────────────────────────────
                const SizedBox(height: 20),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 24, height: 24,
                    child: Checkbox(
                      value: _agreed,
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text.rich(TextSpan(
                      text: 'I agree to the ',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      children: [
                        TextSpan(text: 'Terms of Service',
                            style: TextStyle(color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline)),
                        TextSpan(text: ' and '),
                        TextSpan(text: 'Privacy Policy',
                            style: TextStyle(color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline)),
                      ],
                    )),
                  ),
                ]),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                        : const Text('Create Account & Get Started',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),

                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Already have an account? ',
                      style: TextStyle(color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: const Text('Sign In',
                        style: TextStyle(color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 32),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
