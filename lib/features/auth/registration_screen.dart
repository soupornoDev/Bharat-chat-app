import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'otp_verification_screen.dart';

/// SCREEN 04: Registration Screen
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _agreeTerms = true;
  String? _errorMsg;

  double get _passwordStrength {
    final p = _passCtrl.text;
    if (p.isEmpty) return 0;
    double score = 0.25;
    if (p.length >= 8) score += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[0-9]').hasMatch(p)) score += 0.25;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(p)) score += 0.25;
    return score;
  }

  Color get _strengthColor {
    if (_passwordStrength <= 0.25) return BcTokens.error;
    if (_passwordStrength <= 0.5) return BcTokens.warning;
    if (_passwordStrength <= 0.75) return BcTokens.info;
    return BcTokens.success;
  }

  String get _strengthLabel {
    if (_passwordStrength == 0) return 'Enter password';
    if (_passwordStrength <= 0.25) return 'Weak';
    if (_passwordStrength <= 0.5) return 'Fair';
    if (_passwordStrength <= 0.75) return 'Good';
    return 'Strong cryptographic password';
  }

  void _createAccount() {
    if (_nameCtrl.text.trim().isEmpty || _contactCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Please fill in your full name and phone/email.');
      return;
    }
    if (_passCtrl.text != _confirmCtrl.text) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }
    if (!_agreeTerms) {
      setState(() => _errorMsg = 'Please accept the Privacy Policy and Terms.');
      return;
    }
    setState(() => _errorMsg = null);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(contact: _contactCtrl.text.trim()),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _contactCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 480,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BcTokens.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join Bharat Chat', style: context.tt.headlineMedium),
                const SizedBox(height: BcTokens.s8),
                Text('Your keys are generated locally on your device.', style: context.tt.bodyMedium),
                if (_errorMsg != null) ...[
                  const SizedBox(height: BcTokens.s12),
                  BcBannerNotice(icon: Icons.error_outline_rounded, text: _errorMsg!, color: BcTokens.error),
                ],
                const SizedBox(height: BcTokens.s24),
                BcTextField(
                  controller: _nameCtrl,
                  label: 'Full Name',
                  hint: 'Aarav Sharma',
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _userCtrl,
                  label: 'Username',
                  hint: '@aarav_sharma',
                  prefixIcon: Icons.alternate_email_rounded,
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _contactCtrl,
                  label: 'Email or Phone',
                  hint: '+91 98765 43210',
                  prefixIcon: Icons.phone_android_rounded,
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _passCtrl,
                  label: 'Password',
                  hint: 'Create strong password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscurePass,
                  onChanged: (_) => setState(() {}),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
                const SizedBox(height: BcTokens.s8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(BcTokens.rFull),
                  child: LinearProgressIndicator(
                    value: _passwordStrength,
                    minHeight: 5,
                    backgroundColor: context.bc.border,
                    valueColor: AlwaysStoppedAnimation(_strengthColor),
                  ),
                ),
                const SizedBox(height: 6),
                Text(_strengthLabel, style: context.tt.bodySmall?.copyWith(color: _strengthColor)),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _confirmCtrl,
                  label: 'Confirm Password',
                  hint: 'Re-enter password',
                  prefixIcon: Icons.verified_user_outlined,
                  obscureText: _obscurePass,
                ),
                const SizedBox(height: BcTokens.s16),
                CheckboxListTile(
                  value: _agreeTerms,
                  onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  activeColor: context.bc.accent,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'I agree to Bharat Chat Terms of Service & Zero-Knowledge Privacy Policy.',
                    style: context.tt.bodySmall,
                  ),
                ),
                const SizedBox(height: BcTokens.s16),
                BcPrimaryButton(
                  label: 'Create Account',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _createAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
