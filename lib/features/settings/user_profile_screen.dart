import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../auth/login_screen.dart';
import '../auth/onboarding_screen.dart';
import '../auth/otp_verification_screen.dart';
import '../auth/profile_setup_screen.dart';
import '../auth/registration_screen.dart';
import '../auth/splash_screen.dart';
import '../calling/video_call_screen.dart';
import '../calling/voice_call_screen.dart';
import '../messaging/attachment_picker_screen.dart';
import '../messaging/contacts_screen.dart';
import '../messaging/global_search_screen.dart';
import '../messaging/individual_chat_screen.dart';
import '../messaging/media_viewer_screen.dart';
import '../social/broadcast_channels_screen.dart';
import '../social/call_history_screen.dart';
import '../social/create_status_screen.dart';
import '../social/group_chat_screen.dart';
import '../social/group_info_screen.dart';
import '../social/status_updates_screen.dart';
import 'linked_devices_screen.dart';
import 'privacy_security_screen.dart';
import 'settings_appearance_screen.dart';

/// SCREEN 21: User Profile Screen
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  void _showQrModal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('My Bharat Chat QR'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(BcTokens.r16),
              ),
              child: const Center(
                child: Icon(Icons.qr_code_2_rounded, size: 150, color: Colors.black87),
              ),
            ),
            const SizedBox(height: BcTokens.s12),
            Text(BcMockData.currentUserHandle, style: context.tt.titleSmall),
            Text('Scan to verify & start encrypted chat', style: context.tt.bodySmall),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _editProfileModal() {
    final nameCtrl = TextEditingController(text: BcMockData.currentUserName);
    final bioCtrl = TextEditingController(text: BcMockData.currentUserBio);
    showModalBottomSheet(
      context: context,
      backgroundColor: context.bc.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BcTokens.r24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(BcTokens.s24, BcTokens.s24, BcTokens.s24, MediaQuery.of(ctx).viewInsets.bottom + BcTokens.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Edit Profile', style: context.tt.titleLarge),
            const SizedBox(height: BcTokens.s16),
            BcTextField(controller: nameCtrl, label: 'Display Name', hint: 'Full name', prefixIcon: Icons.person_outline),
            const SizedBox(height: BcTokens.s12),
            BcTextField(controller: bioCtrl, label: 'Bio', hint: 'About you', prefixIcon: Icons.edit_note_rounded),
            const SizedBox(height: BcTokens.s16),
            BcPrimaryButton(
              label: 'Save Changes',
              onPressed: () {
                setState(() {
                  BcMockData.currentUserName = nameCtrl.text.trim();
                  BcMockData.currentUserBio = bioCtrl.text.trim();
                });
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openAllScreensDirectory() {
    final entries = <(String, WidgetBuilder)>[
      ('01. Splash Screen', (_) => const BharatSplashScreen()),
      ('02. Onboarding', (_) => const OnboardingScreen()),
      ('03. Login', (_) => const LoginScreen()),
      ('04. Registration', (_) => const RegistrationScreen()),
      ('05. OTP Verification', (_) => const OtpVerificationScreen(contact: '+91 9876543210')),
      ('06. Profile Setup', (_) => const ProfileSetupScreen()),
      ('08. Contacts', (_) => const ContactsScreen()),
      ('09. Individual Chat', (_) => IndividualChatScreen(thread: BcMockData.chats.first)),
      ('10. Attachment Picker', (_) => const AttachmentPickerScreen()),
      ('11. Media Viewer', (_) => const MediaViewerScreen(senderName: 'Ananya Verma', timestamp: '10:42 AM', mediaLabel: 'Design_Preview.png')),
      ('12. Global Search', (_) => const GlobalSearchScreen()),
      ('13. Status / Updates', (_) => const StatusUpdatesScreen()),
      ('14. Create Status', (_) => const CreateStatusScreen()),
      ('15. Group Chat', (_) => GroupChatScreen(thread: BcMockData.chats[1])),
      ('16. Group Info', (_) => GroupInfoScreen(thread: BcMockData.chats[1])),
      ('17. Broadcast Channels', (_) => const BroadcastChannelsScreen()),
      ('18. Call History', (_) => const CallHistoryScreen()),
      ('19. Voice Call', (_) => const VoiceCallScreen(contactName: 'Ananya Verma', avatarColor: BcTokens.primaryViolet)),
      ('20. Video Call', (_) => const VideoCallScreen(contactName: 'Priya Menon', avatarColor: BcTokens.saffronAccent)),
      ('22. Privacy & Security', (_) => const PrivacySecurityScreen()),
      ('23. Linked Devices', (_) => const LinkedDevicesScreen()),
      ('24. Settings & Appearance', (_) => const SettingsAppearanceScreen()),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: context.bc.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BcTokens.r24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (ctx, scrollCtrl) => ListView.builder(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(BcTokens.s16),
          itemCount: entries.length + 1,
          itemBuilder: (ctx, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: BcTokens.s12),
                child: Text('All 24 Bharat Chat Screens', style: context.tt.titleLarge),
              );
            }
            final item = entries[i - 1];
            return ListTile(
              title: Text(item.$1),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: item.$2));
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.all(BcTokens.s16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Profile', style: context.tt.headlineMedium),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.qr_code_rounded), onPressed: _showQrModal),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SettingsAppearanceScreen()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: BcTokens.s16),
              BcSectionCard(
                child: Column(
                  children: [
                    BcAvatar(name: BcMockData.currentUserName, color: context.bc.accent, radius: 44, isOnline: true),
                    const SizedBox(height: BcTokens.s12),
                    Text(BcMockData.currentUserName, style: context.tt.headlineSmall),
                    Text(BcMockData.currentUserHandle, style: context.tt.bodySmall?.copyWith(color: context.bc.accent)),
                    const SizedBox(height: BcTokens.s8),
                    Text(BcMockData.currentUserBio, style: context.tt.bodyMedium, textAlign: TextAlign.center),
                    const SizedBox(height: BcTokens.s16),
                    Row(
                      children: [
                        Expanded(
                          child: BcSecondaryButton(label: 'Edit Profile', icon: Icons.edit_outlined, onPressed: _editProfileModal),
                        ),
                        const SizedBox(width: BcTokens.s12),
                        Expanded(
                          child: BcSecondaryButton(
                            label: 'Share Profile',
                            icon: Icons.share_outlined,
                            onPressed: _showQrModal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: BcTokens.s16),
              BcSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.security_rounded, color: context.bc.accent),
                      title: const Text('Privacy & Security'),
                      subtitle: const Text('E2EE verification, biometric lock, sessions'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacySecurityScreen())),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.devices_rounded, color: context.bc.accent),
                      title: const Text('Linked Devices'),
                      subtitle: const Text('Manage desktop, tablet & web sessions'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LinkedDevicesScreen())),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.palette_outlined, color: context.bc.accent),
                      title: const Text('Settings & Appearance'),
                      subtitle: const Text('Dark/Light theme, accent color, wallpapers'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsAppearanceScreen())),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.apps_rounded, color: BcTokens.saffronAccent),
                      title: const Text('Screen Explorer (24 Screens)'),
                      subtitle: const Text('Jump directly to any screen in Bharat Chat'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _openAllScreensDirectory,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
