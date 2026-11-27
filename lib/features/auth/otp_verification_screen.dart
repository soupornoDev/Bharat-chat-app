import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'profile_setup_screen.dart';

/// SCREEN 05: OTP Verification Screen
class OtpVerificationScreen extends StatefulWidget {
  final String contact;
  const OtpVerificationScreen({super.key, required this.contact});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  Timer? _timer;
  int _secondsLeft = 45;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _maskedContact {
    final c = widget.contact;
    if (c.length <= 4) return c;
    return '${c.substring(0, 3)}••••${c.substring(c.length - 3)}';
  }

  void _verify() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 6 || code == '000000') {
      setState(() => _errorText = 'Invalid 6-digit verification code. Try any digits except 000000.');
      return;
    }
    setState(() => _errorText = null);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Verify Identity')),
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 460,
          child: Padding(
            padding: const EdgeInsets.all(BcTokens.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Enter 6-digit code', style: context.tt.headlineMedium),
                const SizedBox(height: BcTokens.s8),
                RichText(
                  text: TextSpan(
                    style: context.tt.bodyMedium,
                    children: [
                      const TextSpan(text: 'We sent an encrypted verification code to '),
                      TextSpan(
                        text: _maskedContact,
                        style: TextStyle(color: context.bc.textPrimary, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text('Change contact', style: TextStyle(color: context.bc.accent, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: BcTokens.s24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    return SizedBox(
                      width: 48,
                      height: 58,
                      child: TextField(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: context.tt.headlineSmall,
                        onChanged: (val) {
                          if (val.isNotEmpty && i < 5) {
                            _focusNodes[i + 1].requestFocus();
                          } else if (val.isEmpty && i > 0) {
                            _focusNodes[i - 1].requestFocus();
                          }
                        },
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: context.bc.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(BcTokens.r12),
                            borderSide: BorderSide(color: _errorText != null ? BcTokens.error : context.bc.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(BcTokens.r12),
                            borderSide: BorderSide(color: context.bc.accent, width: 1.8),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: BcTokens.s12),
                  Text(_errorText!, style: context.tt.bodySmall?.copyWith(color: BcTokens.error)),
                ],
                const SizedBox(height: BcTokens.s24),
                Center(
                  child: _secondsLeft > 0
                      ? Text('Resend code in 00:${_secondsLeft.toString().padLeft(2, '0')}', style: context.tt.bodyMedium)
                      : TextButton(
                          onPressed: _startTimer,
                          child: Text('Resend Verification Code', style: TextStyle(color: context.bc.accent, fontWeight: FontWeight.w700)),
                        ),
                ),
                const Spacer(),
                BcPrimaryButton(
                  label: 'Verify & Continue',
                  icon: Icons.verified_rounded,
                  onPressed: _verify,
                ),
                const SizedBox(height: BcTokens.s8),
                Center(
                  child: TextButton(
                    onPressed: () {
                      const demo = ['4', '8', '2', '9', '1', '6'];
                      for (int i = 0; i < 6; i++) {
                        _controllers[i].text = demo[i];
                      }
                      setState(() => _errorText = null);
                    },
                    child: Text('Auto-fill Demo Code', style: context.tt.bodySmall?.copyWith(color: context.bc.accent)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
