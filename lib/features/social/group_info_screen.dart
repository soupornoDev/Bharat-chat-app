import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';

/// SCREEN 16: Group Information Screen
class GroupInfoScreen extends StatefulWidget {
  final ChatThread thread;
  const GroupInfoScreen({super.key, required this.thread});

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  bool _muted = false;
  bool _onlyAdminsPost = false;

  @override
  Widget build(BuildContext context) {
    final members = BcMockData.contacts;

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(title: const Text('Group Info')),
      body: BcResponsiveCenter(
        maxWidth: 680,
        child: ListView(
          padding: const EdgeInsets.all(BcTokens.s16),
          children: [
            Center(
              child: Column(
                children: [
                  BcAvatar(name: widget.thread.name, color: widget.thread.avatarColor, radius: 44, icon: Icons.groups_rounded),
                  const SizedBox(height: BcTokens.s12),
                  Text(widget.thread.name, style: context.tt.headlineSmall),
                  const SizedBox(height: 4),
                  Text('Group • ${widget.thread.memberCount} members', style: context.tt.bodyMedium),
                  const SizedBox(height: BcTokens.s12),
                  Text(
                    'Official encrypted workspace for design systems, release reviews, and team coordination.',
                    textAlign: TextAlign.center,
                    style: context.tt.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: BcTokens.s24),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: BcSecondaryButton(
                    label: 'Add Member',
                    icon: Icons.person_add_outlined,
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invite dialog opened')),
                    ),
                  ),
                ),
                const SizedBox(width: BcTokens.s12),
                Expanded(
                  child: BcSecondaryButton(
                    label: 'Invite Link',
                    icon: Icons.link_rounded,
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Group invite link copied')),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: BcTokens.s16),

            // Shared Media Strip
            BcSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SHARED MEDIA & LINKS (18)', style: context.tt.labelSmall),
                  const SizedBox(height: BcTokens.s12),
                  SizedBox(
                    height: 64,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 5,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => Container(
                        width: 64,
                        decoration: BoxDecoration(
                          gradient: BcTokens.brandGradient,
                          borderRadius: BorderRadius.circular(BcTokens.r12),
                        ),
                        child: const Icon(Icons.photo_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: BcTokens.s12),

            // Controls & Permissions
            BcSectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    value: _muted,
                    onChanged: (v) => setState(() => _muted = v),
                    title: const Text('Mute Notifications'),
                    secondary: const Icon(Icons.notifications_off_outlined),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _onlyAdminsPost,
                    onChanged: (v) => setState(() => _onlyAdminsPost = v),
                    title: const Text('Group Permissions: Admins Only'),
                    subtitle: const Text('Only admins can send messages'),
                    secondary: const Icon(Icons.admin_panel_settings_outlined),
                    activeThumbColor: context.bc.accent,
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.push_pin_outlined),
                    title: Text('Pinned Messages'),
                    trailing: Text('2'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: BcTokens.s16),

            Text('MEMBERS (${members.length})', style: context.tt.labelSmall),
            const SizedBox(height: BcTokens.s8),
            ...List.generate(members.length, (i) {
              final m = members[i];
              final isAdmin = i < 2;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BcSectionCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      BcAvatar(name: m.name, color: m.color, radius: 20, isOnline: m.isOnline),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name, style: context.tt.titleSmall),
                            Text(m.username, style: context.tt.bodySmall),
                          ],
                        ),
                      ),
                      if (isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: context.bc.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(BcTokens.rFull),
                          ),
                          child: Text('Admin', style: context.tt.labelSmall?.copyWith(color: context.bc.accent)),
                        ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: BcTokens.s16),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: BcTokens.error,
                side: const BorderSide(color: BcTokens.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BcTokens.r16)),
              ),
              icon: const Icon(Icons.exit_to_app_rounded),
              label: const Text('Leave Group', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
