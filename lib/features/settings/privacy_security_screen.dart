import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'linked_devices_screen.dart';

/// SCREEN 22: Privacy & Security Screen
class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  String _lastSeen = 'My Contacts';
  String _onlineVis = 'Everyone';
  String _profileVis = 'My Contacts';
  String _disappearing = '7 Days';
  bool _readReceipts = true;
  bool _appLock = true;
  bool _biometricLock = true;
  bool _twoStep = true;

  void _showSafetyNumberDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('Security Verification'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_user_rounded, size: 48, color: BcTokens.success),
            SizedBox(height: 12),
            Text(
              '84920  39104  55281  09412\n77410  62934  11805  30492',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700, fontSize: 15),
            ),
            SizedBox(height: 8),
            Text(
              'Compare this safety number with your contact to verify end-to-end encryption.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Privacy & Security')),
      body: BcResponsiveCenter(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(BcTokens.s16),
          children: [
            BcBannerNotice(
              icon: Icons.verified_user_rounded,
              text: 'All personal chats & calls use zero-knowledge End-to-End Encryption.',
              color: BcTokens.success,
              actionText: 'Verify',
              onAction: _showSafetyNumberDialog,
            ),
            const SizedBox(height: BcTokens.s12),

            Text('PRIVACY CONTROLS', style: context.tt.labelSmall),
            const SizedBox(height: BcTokens.s8),
            BcSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _PickerTile(
                    title: 'Last Seen Privacy',
                    value: _lastSeen,
                    options: const ['Everyone', 'My Contacts', 'Nobody'],
                    onChanged: (v) => setState(() => _lastSeen = v),
                  ),
                  const Divider(height: 1),
                  _PickerTile(
                    title: 'Online Visibility',
                    value: _onlineVis,
                    options: const ['Everyone', 'Same as Last Seen'],
                    onChanged: (v) => setState(() => _onlineVis = v),
                  ),
                  const Divider(height: 1),
                  _PickerTile(
                    title: 'Profile Photo & Bio Visibility',
                    value: _profileVis,
                    options: const ['Everyone', 'My Contacts', 'Nobody'],
                    onChanged: (v) => setState(() => _profileVis = v),
                  ),
                  const Divider(height: 1),
                  _PickerTile(
                    title: 'Default Disappearing Messages',
                    value: _disappearing,
                    options: const ['24 Hours', '7 Days', '90 Days', 'Off'],
                    onChanged: (v) => setState(() => _disappearing = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _readReceipts,
                    onChanged: (v) => setState(() => _readReceipts = v),
                    title: const Text('Read Receipts'),
                    subtitle: const Text('If off, you will not send or receive read ticks'),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Blocked Contacts'),
                    trailing: const Text('2 blocked'),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('2 contacts blocked')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: BcTokens.s24),

            Text('SECURITY & AUTHENTICATION', style: context.tt.labelSmall),
            const SizedBox(height: BcTokens.s8),
            BcSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    value: _appLock,
                    onChanged: (v) => setState(() => _appLock = v),
                    title: const Text('App Lock'),
                    subtitle: const Text('Require PIN or biometrics when opening Bharat Chat'),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _biometricLock,
                    onChanged: _appLock ? (v) => setState(() => _biometricLock = v) : null,
                    title: const Text('Biometric Lock (Fingerprint / Face)'),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _twoStep,
                    onChanged: (v) => setState(() => _twoStep = v),
                    title: const Text('Two-Step Verification'),
                    subtitle: const Text('Extra 6-digit PIN when registering phone'),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Active Sessions & Linked Devices'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LinkedDevicesScreen())),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final String title, value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _PickerTile({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: context.bc.surface,
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o, style: context.tt.bodySmall))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
