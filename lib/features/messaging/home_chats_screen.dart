import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../settings/user_profile_screen.dart';
import '../social/group_chat_screen.dart';
import 'contacts_screen.dart';
import 'global_search_screen.dart';
import 'individual_chat_screen.dart';

/// SCREEN 07: Home / Chats Screen
class HomeChatsScreen extends StatefulWidget {
  final ValueChanged<ChatThread>? onSelectThread;
  final String? selectedThreadId;

  const HomeChatsScreen({
    super.key,
    this.onSelectThread,
    this.selectedThreadId,
  });

  @override
  State<HomeChatsScreen> createState() => _HomeChatsScreenState();
}

class _HomeChatsScreenState extends State<HomeChatsScreen> {
  String _filter = 'All';
  bool _showArchived = false;
  bool _isLoading = false;
  bool _simulateOffline = false;

  List<ChatThread> get _filteredChats {
    return BcMockData.chats.where((c) {
      if (c.isArchived) return false;
      if (_filter == 'Unread') return c.unreadCount > 0;
      if (_filter == 'Groups') return c.isGroup;
      return true;
    }).toList();
  }

  List<ChatThread> get _archivedChats =>
      BcMockData.chats.where((c) => c.isArchived).toList();

  void _openThread(ChatThread thread) {
    if (widget.onSelectThread != null) {
      widget.onSelectThread!(thread);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => thread.isGroup
            ? GroupChatScreen(thread: thread)
            : IndividualChatScreen(thread: thread),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeChats = _filteredChats;
    final pinned = activeChats.where((c) => c.isPinned).toList();
    final recent = activeChats.where((c) => !c.isPinned).toList();
    final archived = _archivedChats;

    return Scaffold(
      backgroundColor: context.bc.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ContactsScreen()),
        ),
        backgroundColor: context.bc.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_square),
        label: const Text('New Chat', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Branding + State Toggle + Profile Shortcut
            Padding(
              padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s12, BcTokens.s16, BcTokens.s8),
              child: Row(
                children: [
                  const BharatChatMark(size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: context.tt.titleLarge,
                            children: [
                              const TextSpan(text: 'Bharat'),
                              TextSpan(text: 'Chat', style: TextStyle(color: context.bc.accent)),
                            ],
                          ),
                        ),
                        Text('End-to-End Encrypted', style: context.tt.bodySmall?.copyWith(fontSize: 10.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Toggle Offline / Loading Preview',
                    icon: Icon(
                      _simulateOffline ? Icons.cloud_off_rounded : Icons.wifi_tethering_rounded,
                      color: _simulateOffline ? BcTokens.warning : context.bc.textSecondary,
                    ),
                    onPressed: () async {
                      setState(() => _isLoading = true);
                      await Future.delayed(const Duration(milliseconds: 550));
                      if (!mounted) return;
                      setState(() {
                        _isLoading = false;
                        _simulateOffline = !_simulateOffline;
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const UserProfileScreen()),
                    ),
                    child: BcAvatar(
                      name: BcMockData.currentUserName,
                      color: context.bc.accent,
                      radius: 19,
                      isOnline: true,
                    ),
                  ),
                ],
              ),
            ),

            if (_simulateOffline)
              BcBannerNotice(
                icon: Icons.wifi_off_rounded,
                text: 'Offline mode — Messages queued locally until connection resumes.',
                color: BcTokens.warning,
                actionText: 'Retry',
                onAction: () => setState(() => _simulateOffline = false),
              ),

            // Search Bar (opens Screen 12 Global Search)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s8),
              child: BcSearchField(
                readOnly: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
                ),
              ),
            ),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s4),
              child: Row(
                children: ['All', 'Unread', 'Groups'].map((chip) {
                  final selected = _filter == chip;
                  return Padding(
                    padding: const EdgeInsets.only(right: BcTokens.s8),
                    child: ChoiceChip(
                      label: Text(chip),
                      selected: selected,
                      onSelected: (_) => setState(() => _filter = chip),
                      selectedColor: context.bc.accent.withValues(alpha: 0.2),
                      backgroundColor: context.bc.surface,
                      side: BorderSide(color: selected ? context.bc.accent : context.bc.border),
                      labelStyle: TextStyle(
                        color: selected ? context.bc.accent : context.bc.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Conversations List
            Expanded(
              child: _isLoading
                  ? const BcLoadingSkeleton(rows: 5)
                  : activeChats.isEmpty
                      ? BcStateView(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: 'No conversations found',
                          message: 'Try switching filters or start a new private conversation.',
                          actionLabel: 'Show All Chats',
                          onAction: () => setState(() => _filter = 'All'),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(BcTokens.s16, BcTokens.s8, BcTokens.s16, 88),
                          children: [
                            // Archived Chats Bar
                            if (archived.isNotEmpty) ...[
                              BcSectionCard(
                                padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: BcTokens.s12),
                                onTap: () => setState(() => _showArchived = !_showArchived),
                                child: Row(
                                  children: [
                                    Icon(Icons.archive_outlined, color: context.bc.accent, size: 20),
                                    const SizedBox(width: BcTokens.s12),
                                    Expanded(
                                      child: Text('Archived Chats', style: context.tt.titleSmall),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: context.bc.elevated,
                                        borderRadius: BorderRadius.circular(BcTokens.rFull),
                                      ),
                                      child: Text('${archived.length}', style: context.tt.bodySmall),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(_showArchived ? Icons.expand_less : Icons.expand_more, color: context.bc.textSecondary),
                                  ],
                                ),
                              ),
                              if (_showArchived) ...[
                                const SizedBox(height: BcTokens.s8),
                                ...archived.map((c) => _ChatRow(
                                      thread: c,
                                      selected: c.id == widget.selectedThreadId,
                                      onTap: () => _openThread(c),
                                    )),
                              ],
                              const SizedBox(height: BcTokens.s16),
                            ],

                            if (pinned.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: BcTokens.s8, left: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.push_pin_rounded, size: 14, color: context.bc.textSecondary),
                                    const SizedBox(width: 6),
                                    Text('PINNED', style: context.tt.labelSmall),
                                  ],
                                ),
                              ),
                              ...pinned.map((c) => _ChatRow(
                                    thread: c,
                                    selected: c.id == widget.selectedThreadId,
                                    onTap: () => _openThread(c),
                                  )),
                              const SizedBox(height: BcTokens.s12),
                            ],

                            if (recent.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: BcTokens.s8, left: 4),
                                child: Text('RECENT CONVERSATIONS', style: context.tt.labelSmall),
                              ),
                              ...recent.map((c) => _ChatRow(
                                    thread: c,
                                    selected: c.id == widget.selectedThreadId,
                                    onTap: () => _openThread(c),
                                  )),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  final ChatThread thread;
  final bool selected;
  final VoidCallback onTap;

  const _ChatRow({
    required this.thread,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: BcTokens.s8),
      child: Material(
        color: selected ? context.bc.accent.withValues(alpha: 0.14) : context.bc.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BcTokens.r16),
          side: BorderSide(color: selected ? context.bc.accent : context.bc.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BcTokens.r16),
          child: Padding(
            padding: const EdgeInsets.all(BcTokens.s12),
            child: Row(
              children: [
                BcAvatar(
                  name: thread.name,
                  color: thread.avatarColor,
                  radius: 25,
                  isOnline: thread.isOnline,
                  icon: thread.isGroup ? Icons.groups_rounded : null,
                ),
                const SizedBox(width: BcTokens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              thread.name,
                              style: context.tt.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            thread.timestamp,
                            style: context.tt.bodySmall?.copyWith(
                              color: thread.unreadCount > 0 ? context.bc.accent : context.bc.textSecondary,
                              fontWeight: thread.unreadCount > 0 ? FontWeight.w700 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              thread.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.tt.bodyMedium,
                            ),
                          ),
                          if (thread.unreadCount > 0)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.bc.accent,
                                borderRadius: BorderRadius.circular(BcTokens.rFull),
                              ),
                              child: Text(
                                '${thread.unreadCount}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    ],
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
