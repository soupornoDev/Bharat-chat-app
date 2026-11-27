import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'group_info_screen.dart';

/// SCREEN 15: Group Chat Screen
class GroupChatScreen extends StatefulWidget {
  final ChatThread thread;
  const GroupChatScreen({super.key, required this.thread});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _ctrl = TextEditingController();
  bool _showPinnedBanner = true;

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      widget.thread.messages.add(
        ChatMessage(
          id: 'gm_${DateTime.now().millisecondsSinceEpoch}',
          senderId: 'me',
          senderName: 'Aarav',
          text: t,
          timestamp: 'Now',
          isMe: true,
        ),
      );
      _ctrl.clear();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => GroupInfoScreen(thread: widget.thread)),
          ),
          child: Row(
            children: [
              BcAvatar(
                name: widget.thread.name,
                color: widget.thread.avatarColor,
                radius: 19,
                icon: Icons.groups_rounded,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.thread.name, style: context.tt.titleMedium, overflow: TextOverflow.ellipsis),
                    Text('${widget.thread.memberCount} members • Tap for info', style: context.tt.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => GroupInfoScreen(thread: widget.thread)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showPinnedBanner)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: 10),
              decoration: BoxDecoration(
                color: context.bc.surface,
                border: Border(bottom: BorderSide(color: context.bc.border)),
              ),
              child: Row(
                children: [
                  Icon(Icons.push_pin_rounded, size: 16, color: context.bc.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PINNED ANNOUNCEMENT', style: context.tt.labelSmall?.copyWith(color: context.bc.accent)),
                        Text('Q4 Design System Specification — All 24 screens unified.', style: context.tt.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () => setState(() => _showPinnedBanner = false),
                  ),
                ],
              ),
            ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(BcTokens.s16),
              itemCount: widget.thread.messages.length,
              itemBuilder: (context, i) {
                final m = widget.thread.messages[i];
                if (m.isAnnouncement) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: context.bc.elevated,
                        borderRadius: BorderRadius.circular(BcTokens.rFull),
                      ),
                      child: Text(m.text, style: context.tt.bodySmall),
                    ),
                  );
                }

                return Align(
                  alignment: m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 300),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: m.isMe ? context.bc.bubbleOutgoing : context.bc.bubbleIncoming,
                      borderRadius: BorderRadius.circular(BcTokens.r16),
                      border: m.isMe ? null : Border.all(color: context.bc.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!m.isMe)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              m.senderName,
                              style: TextStyle(color: BcTokens.saffronAccent, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        Text(
                          m.text,
                          style: TextStyle(color: m.isMe ? Colors.white : context.bc.textPrimary, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(m.timestamp, style: TextStyle(color: m.isMe ? Colors.white70 : context.bc.textSecondary, fontSize: 10.5)),
                            if (m.reactions.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(m.reactions.join(' '), style: const TextStyle(fontSize: 12)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(BcTokens.s12, 8, BcTokens.s12, 12),
            decoration: BoxDecoration(
              color: context.bc.surface,
              border: Border(top: BorderSide(color: context.bc.border)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.alternate_email_rounded),
                  tooltip: 'Mention member',
                  onPressed: () => setState(() => _ctrl.text += '@'),
                ),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: InputDecoration(
                      hintText: 'Message ${widget.thread.name}...',
                      filled: true,
                      fillColor: context.bc.bg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(BcTokens.rFull), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: context.bc.accent,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    onPressed: _send,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
