import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 23: Linked Devices Screen
class LinkedDevicesScreen extends StatefulWidget {
  const LinkedDevicesScreen({super.key});

  @override
  State<LinkedDevicesScreen> createState() => _LinkedDevicesScreenState();
}

class _LinkedDevicesScreenState extends State<LinkedDevicesScreen> {
  final List<LinkedDeviceItem> _devices = List.of(BcMockData.linkedDevices);

  void _openQrPairing() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('Link a New Device'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: context.bc.bg,
                borderRadius: BorderRadius.circular(BcTokens.r16),
                border: Border.all(color: context.bc.accent, width: 2),
              ),
              child: Icon(Icons.qr_code_scanner_rounded, size: 84, color: context.bc.accent),
            ),
            const SizedBox(height: BcTokens.s12),
            Text(
              'Point your camera at the QR code on Bharat Chat Desktop, Tablet, or Web.',
              textAlign: TextAlign.center,
              style: context.tt.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() {
                _devices.add(
                  const LinkedDeviceItem(
                    id: 'd_new',
                    name: 'iPad Pro M4',
                    platform: 'iPadOS 19',
                    lastActive: 'Active now',
                    isOnline: true,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Simulate Pair'),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(LinkedDeviceItem device) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('Remove Linked Device?'),
        content: Text('Log out and revoke encryption keys for ${device.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() => _devices.removeWhere((d) => d.id == device.id));
              Navigator.pop(ctx);
            },
            child: const Text('Remove', style: TextStyle(color: BcTokens.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _devices.firstWhere((d) => d.isCurrent, orElse: () => _devices.first);
    final others = _devices.where((d) => !d.isCurrent).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Linked Devices')),
      body: BcResponsiveCenter(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(BcTokens.s16),
          children: [
            BcSectionCard(
              child: Column(
                children: [
                  Icon(Icons.devices_other_rounded, size: 52, color: context.bc.accent),
                  const SizedBox(height: BcTokens.s12),
                  Text('Use Bharat Chat on up to 4 devices', style: context.tt.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Text('Every device syncs end-to-end encrypted messages independently.', style: context.tt.bodySmall, textAlign: TextAlign.center),
                  const SizedBox(height: BcTokens.s16),
                  BcPrimaryButton(label: 'Link a Device', icon: Icons.qr_code_scanner_rounded, onPressed: _openQrPairing),
                ],
              ),
            ),
            const SizedBox(height: BcTokens.s24),

            Text('CURRENT DEVICE', style: context.tt.labelSmall),
            const SizedBox(height: BcTokens.s8),
            BcSectionCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(backgroundColor: context.bc.elevated, child: Icon(Icons.smartphone_rounded, color: context.bc.accent)),
                title: Text(current.name, style: context.tt.titleSmall),
                subtitle: Text('${current.platform} • ${current.lastActive}'),
                trailing: const Icon(Icons.check_circle_rounded, color: BcTokens.success),
              ),
            ),
            const SizedBox(height: BcTokens.s16),

            Text('LINKED SESSIONS (${others.length})', style: context.tt.labelSmall),
            const SizedBox(height: BcTokens.s8),
            ...others.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: BcTokens.s8),
                  child: BcSectionCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: context.bc.elevated,
                        child: Icon(
                          d.platform.contains('Windows') ? Icons.desktop_windows_rounded : Icons.laptop_mac_rounded,
                          color: context.bc.accent,
                        ),
                      ),
                      title: Text(d.name, style: context.tt.titleSmall),
                      subtitle: Text('${d.platform} • ${d.lastActive}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.logout_rounded, color: BcTokens.error),
                        tooltip: 'Remove device',
                        onPressed: () => _confirmRemove(d),
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
