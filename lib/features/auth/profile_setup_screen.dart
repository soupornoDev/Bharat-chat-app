import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../navigation/app_shell.dart';

/// SCREEN 06: Profile Setup Screen
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: BcMockData.currentUserName);
  final _usernameCtrl = TextEditingController(text: BcMockData.currentUserHandle);
  final _bioCtrl = TextEditingController(text: BcMockData.currentUserBio);
  Color _avatarColor = BcTokens.primaryViolet;

  void _openPhotoPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.bc.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(BcTokens.r24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(BcTokens.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Profile Photo', style: context.tt.titleLarge),
            const SizedBox(height: BcTokens.s16),
            ListTile(
              leading: CircleAvatar(backgroundColor: context.bc.elevated, child: Icon(Icons.camera_alt_rounded, color: context.bc.accent)),
              title: const Text('Take Photo with Camera'),
              onTap: () {
                setState(() => _avatarColor = BcTokens.electricIndigo);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: CircleAvatar(backgroundColor: context.bc.elevated, child: Icon(Icons.photo_library_rounded, color: context.bc.accent)),
              title: const Text('Choose from Gallery'),
              onTap: () {
                setState(() => _avatarColor = BcTokens.oceanBlue);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeSetup() async {
    BcMockData.currentUserName = _nameCtrl.text.trim().isEmpty ? 'Aarav Sharma' : _nameCtrl.text.trim();
    BcMockData.currentUserHandle = _usernameCtrl.text.trim().isEmpty ? '@aarav' : _usernameCtrl.text.trim();
    BcMockData.currentUserBio = _bioCtrl.text.trim();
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

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Profile Setup')),
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 460,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BcTokens.s24),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _openPhotoPicker,
                  child: Stack(
                    children: [
                      BcAvatar(name: _nameCtrl.text, color: _avatarColor, radius: 52),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: context.bc.accent,
                          child: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BcTokens.s12),
                Text('Tap to choose camera or gallery', style: context.tt.bodySmall),
                const SizedBox(height: BcTokens.s24),
                BcTextField(
                  controller: _nameCtrl,
                  label: 'Full Name',
                  hint: 'Your display name',
                  prefixIcon: Icons.badge_outlined,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _usernameCtrl,
                  label: 'Username',
                  hint: '@username',
                  prefixIcon: Icons.alternate_email_rounded,
                ),
                const SizedBox(height: BcTokens.s16),
                BcTextField(
                  controller: _bioCtrl,
                  label: 'Bio',
                  hint: 'Tell contacts about yourself',
                  prefixIcon: Icons.edit_note_rounded,
                  maxLines: 2,
                ),
                const SizedBox(height: BcTokens.s32),
                BcPrimaryButton(
                  label: 'Continue to Bharat Chat',
                  icon: Icons.check_rounded,
                  onPressed: _completeSetup,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
