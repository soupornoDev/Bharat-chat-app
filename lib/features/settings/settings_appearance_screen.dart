import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../auth/onboarding_screen.dart';
import 'linked_devices_screen.dart';
import 'privacy_security_screen.dart';

/// SCREEN 24: Settings & Appearance Screen
class SettingsAppearanceScreen extends StatefulWidget {
  const SettingsAppearanceScreen({super.key});

  @override
  State<SettingsAppearanceScreen> createState() => _SettingsAppearanceScreenState();
}

class _SettingsAppearanceScreenState extends State<SettingsAppearanceScreen> {
  String _language = 'English (India)';
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    final tc = BcThemeController.instance;

    return AnimatedBuilder(
      animation: tc,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: context.bc.bg,
          appBar: AppBar(title: const Text('Settings & Appearance')),
          body: BcResponsiveCenter(
            maxWidth: 680,
            child: ListView(
              padding: const EdgeInsets.all(BcTokens.s16),
              children: [
                Text('APPEARANCE & THEME', style: context.tt.labelSmall),
                const SizedBox(height: BcTokens.s8),
                BcSectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme Mode', style: context.tt.titleSmall),
                      const SizedBox(height: BcTokens.s8),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_rounded, size: 16)),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_rounded, size: 16)),
                          ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_rounded, size: 16)),
                        ],
                        selected: {tc.themeMode},
                        onSelectionChanged: (s) => tc.setThemeMode(s.first),
                      ),
                      const SizedBox(height: BcTokens.s16),
                      Text('Accent Color', style: context.tt.titleSmall),
                      const SizedBox(height: BcTokens.s8),
                      Wrap(
                        spacing: 10,
                        children: BcThemeController.accentOptions.map((c) {
                          final sel = tc.accentColor.toARGB32() == c.toARGB32();
                          return GestureDetector(
                            onTap: () => tc.setAccentColor(c),
                            child: CircleAvatar(
                              radius: 17,
                              backgroundColor: c,
                              child: sel ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: BcTokens.s16),
                      Text('Chat Wallpaper', style: context.tt.titleSmall),
                      const SizedBox(height: BcTokens.s8),
                      Row(
                        children: List.generate(4, (i) {
                          final labels = ['Navy Grid', 'Violet Silk', 'Minimal Slate', 'Saffron Glow'];
                          final sel = tc.wallpaperIndex == i;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(labels[i], style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                                selected: sel,
                                onSelected: (_) => tc.setWallpaperIndex(i),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: BcTokens.s8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: tc.reducedMotion,
                        onChanged: tc.setReducedMotion,
                        title: const Text('Reduce Animations'),
                        subtitle: const Text('Respects minimal motion preference'),
                        activeThumbColor: context.bc.accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BcTokens.s24),

                Text('GENERAL SETTINGS', style: context.tt.labelSmall),
                const SizedBox(height: BcTokens.s8),
                BcSectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      const ListTile(
                        leading: Icon(Icons.person_outline_rounded),
                        title: Text('Account'),
                        subtitle: Text('Security notifications, change number'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded),
                        title: const Text('Privacy & Security'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacySecurityScreen())),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_none_rounded),
                        title: const Text('Notifications'),
                        value: _notifications,
                        onChanged: (v) => setState(() => _notifications = v),
                        activeThumbColor: context.bc.accent,
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(Icons.chat_outlined),
                        title: Text('Chat Settings'),
                        subtitle: Text('Enter is send, font size, backup'),
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(Icons.storage_rounded),
                        title: Text('Storage & Data'),
                        subtitle: Text('142 MB cached • Auto-download on Wi-Fi'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.devices_rounded),
                        title: const Text('Linked Devices'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LinkedDevicesScreen())),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language_rounded),
                        title: const Text('App Language'),
                        trailing: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _language,
                            items: const ['English (India)', 'हिन्दी', 'বাংলা', 'தமிழ்']
                                .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _language = v);
                            },
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(Icons.help_outline_rounded),
                        title: Text('Help & Support'),
                      ),
                      const Divider(height: 1),
                      const ListTile(
                        leading: Icon(Icons.info_outline_rounded),
                        title: Text('About Bharat Chat'),
                        trailing: Text('v2.4.0'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BcTokens.s24),
                BcSecondaryButton(
                  label: 'Replay Onboarding Tour',
                  icon: Icons.replay_rounded,
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove('has_seen_onboarding');
                    if (!context.mounted) return;
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OnboardingScreen()));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
