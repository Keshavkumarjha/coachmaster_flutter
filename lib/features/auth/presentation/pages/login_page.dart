// lib/features/auth/presentation/pages/login_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form   = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  final _pass   = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() { _mobile.dispose(); _pass.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await ref.read(authControllerProvider.notifier)
        .login(_mobile.text.trim(), _pass.text);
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

    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(children: [
        // ── Left panel (tablet/desktop) ──────────────────────────────────
        if (isWide)
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF0891B2)],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.school_rounded, color: Colors.white, size: 32),
                        SizedBox(width: 10),
                        Text('CoachMaster',
                            style: TextStyle(
                                color: Colors.white, fontSize: 22,
                                fontWeight: FontWeight.w800)),
                      ]),
                      const Spacer(),
                      const Text('Manage your institute\nlike a pro.',
                          style: TextStyle(
                              color: Colors.white, fontSize: 36,
                              fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 16),
                      const Text(
                        'Track students, attendance, payments, and more — all in one place.',
                        style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 40),
                      ...[
                        ['50,000+', 'Students managed'],
                        ['1,200+', 'Institutes trust us'],
                        ['₹0', 'Up to 49 students'],
                      ].map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                            Text(s[1], style: const TextStyle(color: Colors.white60, fontSize: 12)),
                          ]),
                        ]),
                      )),
                      const Spacer(),
                      const Text('© 2025 CoachMaster. All rights reserved.',
                          style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // ── Right panel: form ─────────────────────────────────────────────
        Expanded(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 48 : 24, vertical: 40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (!isWide) ...[
                      Row(children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.accent]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 10),
                        const Text('CoachMaster',
                            style: TextStyle(fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary)),
                      ]),
                      const SizedBox(height: 32),
                    ],
                    Text('Welcome back',
                        style: Theme.of(context)
                            .textTheme.headlineLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('Sign in to your dashboard',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                    const SizedBox(height: 32),

                    // Mobile
                    TextFormField(
                      controller: _mobile,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                        hintText: '10-digit mobile number',
                        prefixIcon: Icon(Icons.phone_android_outlined),
                      ),
                      validator: Validators.mobile,
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _pass,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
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

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            context.push('/forgot-password'),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Submit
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
                            : const Text('Sign In',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Divider
                    const Row(children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('OR', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                      ),
                      Expanded(child: Divider()),
                    ]),
                    const SizedBox(height: 20),

                    // Register
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/signup'),
                        icon: const Icon(Icons.business_outlined),
                        label: const Text('Register Your Institute',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Join with code
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/join'),
                        icon: const Icon(Icons.group_add_outlined),
                        label: const Text('Join with Branch Code',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),

                    const SizedBox(height: 32),
                    const Center(
                      child: Text('Free for up to 49 students. No credit card needed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textHint)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
