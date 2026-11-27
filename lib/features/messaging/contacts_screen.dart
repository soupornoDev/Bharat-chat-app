import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'individual_chat_screen.dart';

/// SCREEN 08: Contacts Screen
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _searchCtrl = TextEditingController();
  late List<ContactItem> _contacts;

  @override
  void initState() {
    super.initState();
    _contacts = List.of(BcMockData.contacts);
  }

  void _showAddContactDialog() {
    final nameCtrl = TextEditingController();
    final handleCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bc.surface,
        title: const Text('Add Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BcTextField(controller: nameCtrl, label: 'Name', hint: 'Contact name', prefixIcon: Icons.person_outline),
            const SizedBox(height: BcTokens.s12),
            BcTextField(controller: handleCtrl, label: 'Username / Phone', hint: '@username or +91...', prefixIcon: Icons.alternate_email),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _contacts.add(
                    ContactItem(
                      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      username: handleCtrl.text.trim().isEmpty ? '@new_user' : handleCtrl.text.trim(),
                      bio: 'Encrypted contact',
                      isOnline: true,
                      lastSeen: 'Online',
                      color: BcTokens.primaryViolet,
                    ),
                  );
                  _contacts.sort((a, b) => a.name.compareTo(b.name));
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _openContactChat(ContactItem contact) {
    final thread = ChatThread(
      id: 'chat_${contact.id}',
      name: contact.name,
      handle: contact.username,
      lastMessage: '',
      timestamp: 'Now',
      isOnline: contact.isOnline,
      avatarColor: contact.color,
      messages: [
        ChatMessage(
          id: 'init_${contact.id}',
          senderId: contact.id,
          senderName: contact.name,
          text: 'Messages and calls are end-to-end encrypted.',
          timestamp: 'Today',
          isMe: false,
          isAnnouncement: true,
        ),
      ],
    );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => IndividualChatScreen(thread: thread)));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _contacts.where((c) => c.name.toLowerCase().contains(q) || c.username.toLowerCase().contains(q)).toList();
    final recentlyActive = _contacts.where((c) => c.isOnline).toList();

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(icon: const Icon(Icons.person_add_alt_1_rounded), tooltip: 'Add Contact', onPressed: _showAddContactDialog),
        ],
      ),
      body: BcResponsiveCenter(
        maxWidth: 700,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(BcTokens.s16),
              child: BcSearchField(
                controller: _searchCtrl,
                hint: 'Search contacts by name or @username...',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? BcStateView(
                      icon: Icons.person_search_rounded,
                      title: 'No matching contacts',
                      message: 'Invite friends to join Bharat Chat for encrypted messaging.',
                      actionLabel: 'Invite Friends',
                      onAction: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invite link copied: https://bharatchat.in/invite')),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16),
                      children: [
                        if (q.isEmpty) ...[
                          Text('RECENTLY ACTIVE', style: context.tt.labelSmall),
                          const SizedBox(height: BcTokens.s12),
                          SizedBox(
                            height: 90,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: recentlyActive.length,
                              separatorBuilder: (context, index) => const SizedBox(width: BcTokens.s16),
                              itemBuilder: (context, index) {
                                final c = recentlyActive[index];
                                return GestureDetector(
                                  onTap: () => _openContactChat(c),
                                  child: Column(
                                    children: [
                                      BcAvatar(name: c.name, color: c.color, radius: 26, isOnline: true),
                                      const SizedBox(height: 6),
                                      Text(c.name.split(' ').first, style: context.tt.bodySmall),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: BcTokens.s12),
                          BcSectionCard(
                            padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s12),
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invite link copied to clipboard.')),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: context.bc.accent.withValues(alpha: 0.16),
                                  child: Icon(Icons.share_rounded, color: context.bc.accent, size: 20),
                                ),
                                const SizedBox(width: BcTokens.s12),
                                Expanded(child: Text('Invite Friends to Bharat Chat', style: context.tt.titleSmall)),
                                Icon(Icons.chevron_right_rounded, color: context.bc.textSecondary),
                              ],
                            ),
                          ),
                          const SizedBox(height: BcTokens.s16),
                        ],
                        Text('ALL CONTACTS (${filtered.length})', style: context.tt.labelSmall),
                        const SizedBox(height: BcTokens.s8),
                        ...filtered.map((c) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: BcTokens.s8),
                            child: BcSectionCard(
                              padding: const EdgeInsets.all(BcTokens.s12),
                              onTap: () => _openContactChat(c),
                              child: Row(
                                children: [
                                  BcAvatar(name: c.name, color: c.color, radius: 22, isOnline: c.isOnline),
                                  const SizedBox(width: BcTokens.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(c.name, style: context.tt.titleMedium),
                                        Text('${c.username} • ${c.bio}', style: context.tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                  Text(c.lastSeen, style: context.tt.bodySmall),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: BcTokens.s24),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
