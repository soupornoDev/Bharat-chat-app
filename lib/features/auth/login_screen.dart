import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../navigation/app_shell.dart';
import 'otp_verification_screen.dart';
import 'registration_screen.dart';

/// SCREEN 03: Login Screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _contactController = TextEditingController(text: '+91 9876543210');
  final _passwordController = TextEditingController(text: 'Bharat@2026');
  bool _obscurePassword = true;
  String? _contactError;
  String? _passwordError;
  bool _isLoading = false;

  Future<void> _submit() async {
    setState(() {
      _contactError = _contactController.text.trim().isEmpty ? 'Enter your email or phone number' : null;
      _passwordError = _passwordController.text.length < 6 ? 'Password must be at least 6 characters' : null;
    });
    if (_contactError != null || _passwordError != null) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(contact: _contactController.text.trim()),
      ),
    );
  }

  Future<void> _quickSocialLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BcAppShell()),
      (_) => false,
    );
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('Reset Password'),
        content: const Text('We will send an encrypted recovery code to your registered phone or email.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recovery OTP dispatched.')),
              );
            },
            child: const Text('Send Code'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 460,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BcTokens.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: BcTokens.s16),
                const BharatChatMark(size: 56),
                const SizedBox(height: BcTokens.s24),
                Text('Welcome back', style: context.tt.displaySmall),
                const SizedBox(height: BcTokens.s8),
                Text(
                  'Sign in to continue your private, end-to-end encrypted conversations.',
                  style: context.tt.bodyMedium,
                ),
                const SizedBox(height: BcTokens.s32),
                BcTextField(
                  controller: _contactController,
                  label: 'Email or Phone Number',
                  hint: '+91 98765 43210 or name@domain.in',
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _contactError,
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscurePassword,
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: Text('Forgot password?', style: TextStyle(color: context.bc.accent, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: BcTokens.s8),
                BcPrimaryButton(
                  label: 'Login',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: BcTokens.s24),
                Row(
                  children: [
                    Expanded(child: Divider(color: context.bc.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('OR CONTINUE WITH', style: context.tt.labelSmall),
                    ),
                    Expanded(child: Divider(color: context.bc.border)),
                  ],
                ),
                const SizedBox(height: BcTokens.s16),
                Row(
                  children: [
                    Expanded(
                      child: BcSecondaryButton(
                        label: 'Google',
                        icon: Icons.g_mobiledata_rounded,
                        onPressed: _quickSocialLogin,
                      ),
                    ),
                    const SizedBox(width: BcTokens.s12),
                    Expanded(
                      child: BcSecondaryButton(
                        label: 'Apple',
                        icon: Icons.apple_rounded,
                        onPressed: _quickSocialLogin,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BcTokens.s32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('New to Bharat Chat? ', style: context.tt.bodyMedium),
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegistrationScreen()),
                      ),
                      child: Text(
                        'Create Account',
                        style: context.tt.titleSmall?.copyWith(color: context.bc.accent),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
