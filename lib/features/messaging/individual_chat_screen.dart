import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../calling/video_call_screen.dart';
import '../calling/voice_call_screen.dart';
import 'attachment_picker_screen.dart';
import 'media_viewer_screen.dart';

/// SCREEN 09: Individual Conversation Screen
class IndividualChatScreen extends StatefulWidget {
  final ChatThread thread;
  final bool embedded;

  const IndividualChatScreen({
    super.key,
    required this.thread,
    this.embedded = false,
  });

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  ChatMessage? _replyTarget;
  ChatMessage? _editingMessage;
  bool _showEmojiTray = false;
  bool _isRecording = false;
  bool _peerTyping = true;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _typingTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _peerTyping = false);
    });
  }

  void _sendMessage() {
    final txt = _msgCtrl.text.trim();
    if (txt.isEmpty) return;

    setState(() {
      if (_editingMessage != null) {
        final idx = widget.thread.messages.indexWhere((m) => m.id == _editingMessage!.id);
        if (idx != -1) {
          widget.thread.messages[idx] = ChatMessage(
            id: _editingMessage!.id,
            senderId: 'me',
            senderName: 'Aarav',
            text: txt,
            timestamp: _editingMessage!.timestamp,
            isMe: true,
            status: DeliveryStatus.read,
            isEdited: true,
          );
        }
        _editingMessage = null;
      } else {
        widget.thread.messages.add(
          ChatMessage(
            id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
            senderId: 'me',
            senderName: 'Aarav',
            text: txt,
            timestamp: 'Now',
            isMe: true,
            status: DeliveryStatus.delivered,
            replyToSender: _replyTarget?.senderName,
            replyToText: _replyTarget?.text,
          ),
        );
        _replyTarget = null;
      }
      _msgCtrl.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: BcTokens.fast,
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openAttachments() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const AttachmentPickerScreen()),
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        widget.thread.messages.add(
          ChatMessage(
            id: 'att_${DateTime.now().millisecondsSinceEpoch}',
            senderId: 'me',
            senderName: 'Aarav',
            text: result,
            timestamp: 'Now',
            isMe: true,
            status: DeliveryStatus.delivered,
            mediaLabel: result,
          ),
        );
      });
    }
  }

  void _showMessageActions(ChatMessage msg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.bc.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(BcTokens.r24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(BcTokens.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick Reactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['👍', '❤️', '🔥', '👏', '😂', '🔒'].map((emoji) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (!msg.reactions.contains(emoji)) msg.reactions.add(emoji);
                    });
                    Navigator.pop(ctx);
                  },
                  child: CircleAvatar(
                    backgroundColor: context.bc.elevated,
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                );
              }).toList(),
            ),
            const Divider(height: BcTokens.s24),
            ListTile(
              leading: const Icon(Icons.reply_rounded),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _replyTarget = msg);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('Copy Text'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: msg.text));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward_rounded),
              title: const Text('Forward'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message forwarded privately')));
              },
            ),
            if (msg.isMe)
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: const Text('Edit Message'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _editingMessage = msg;
                    _msgCtrl.text = msg.text;
                  });
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: BcTokens.error),
              title: const Text('Delete for Everyone', style: TextStyle(color: BcTokens.error)),
              onTap: () {
                setState(() => widget.thread.messages.removeWhere((m) => m.id == msg.id));
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.thread.messages;
    final hasText = _msgCtrl.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: context.bc.bg,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        titleSpacing: widget.embedded ? 16 : 0,
        title: Row(
          children: [
            BcAvatar(
              name: widget.thread.name,
              color: widget.thread.avatarColor,
              radius: 19,
              isOnline: widget.thread.isOnline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.thread.name, style: context.tt.titleMedium, overflow: TextOverflow.ellipsis),
                  Row(
                    children: [
                      const Icon(Icons.lock_rounded, size: 11, color: BcTokens.success),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _peerTyping
                              ? 'typing...'
                              : (widget.thread.isOnline ? 'Online • Encrypted' : 'End-to-end encrypted'),
                          overflow: TextOverflow.ellipsis,
                          style: context.tt.bodySmall?.copyWith(
                            fontSize: 11,
                            color: _peerTyping ? context.bc.accent : context.bc.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined),
            tooltip: 'Voice Call',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VoiceCallScreen(
                  contactName: widget.thread.name,
                  avatarColor: widget.thread.avatarColor,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            tooltip: 'Video Call',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VideoCallScreen(
                  contactName: widget.thread.name,
                  avatarColor: widget.thread.avatarColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // E2EE Banner + Date Separator
          Expanded(
            child: ListView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(BcTokens.s16),
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    margin: const EdgeInsets.only(bottom: BcTokens.s16),
                    decoration: BoxDecoration(
                      color: context.bc.surface,
                      borderRadius: BorderRadius.circular(BcTokens.r12),
                      border: Border.all(color: context.bc.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 14, color: BcTokens.success),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Secured with Bharat Chat E2E Encryption',
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    margin: const EdgeInsets.only(bottom: BcTokens.s16),
                    decoration: BoxDecoration(
                      color: context.bc.elevated,
                      borderRadius: BorderRadius.circular(BcTokens.rFull),
                    ),
                    child: Text('TODAY', style: context.tt.labelSmall),
                  ),
                ),

                ...List.generate(messages.length, (i) {
                  final msg = messages[i];
                  return Column(
                    children: [
                      if (i == messages.length - 1 && widget.thread.unreadCount > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: context.bc.accent.withValues(alpha: 0.4))),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text('UNREAD MESSAGES', style: context.tt.labelSmall?.copyWith(color: context.bc.accent)),
                              ),
                              Expanded(child: Divider(color: context.bc.accent.withValues(alpha: 0.4))),
                            ],
                          ),
                        ),
                      Dismissible(
                        key: ValueKey(msg.id),
                        direction: DismissDirection.startToEnd,
                        confirmDismiss: (_) async {
                          setState(() => _replyTarget = msg);
                          return false;
                        },
                        background: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Icon(Icons.reply_rounded, color: context.bc.accent),
                          ),
                        ),
                        child: GestureDetector(
                          onLongPress: () => _showMessageActions(msg),
                          onTap: msg.mediaLabel != null
                              ? () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => MediaViewerScreen(
                                        senderName: msg.senderName,
                                        timestamp: msg.timestamp,
                                        mediaLabel: msg.mediaLabel!,
                                      ),
                                    ),
                                  )
                              : null,
                          child: _MessageBubble(msg: msg),
                        ),
                      ),
                    ],
                  );
                }),

                if (_peerTyping)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: context.bc.bubbleIncoming,
                        borderRadius: BorderRadius.circular(BcTokens.r16),
                        border: Border.all(color: context.bc.border),
                      ),
                      child: const _TypingDots(),
                    ),
                  ),
              ],
            ),
          ),

          // Reply / Edit Preview Bar
          if (_replyTarget != null || _editingMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: BcTokens.s16, vertical: 8),
              decoration: BoxDecoration(
                color: context.bc.surface,
                border: Border(top: BorderSide(color: context.bc.border)),
              ),
              child: Row(
                children: [
                  Container(width: 3, height: 32, color: context.bc.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _editingMessage != null ? 'Editing message' : 'Replying to ${_replyTarget!.senderName}',
                          style: context.tt.labelSmall?.copyWith(color: context.bc.accent),
                        ),
                        Text(
                          _editingMessage?.text ?? _replyTarget!.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.tt.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() {
                      _replyTarget = null;
                      _editingMessage = null;
                    }),
                  ),
                ],
              ),
            ),

          // Composer Bar
          Container(
            padding: const EdgeInsets.fromLTRB(BcTokens.s12, 8, BcTokens.s12, 12),
            decoration: BoxDecoration(
              color: context.bc.surface,
              border: Border(top: BorderSide(color: context.bc.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isRecording)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: BcBannerNotice(
                      icon: Icons.mic_rounded,
                      text: 'Recording encrypted voice note... 0:04',
                      color: BcTokens.error,
                      actionText: 'Send',
                      onAction: () {
                        setState(() {
                          _isRecording = false;
                          widget.thread.messages.add(
                            ChatMessage(
                              id: 'vn_${DateTime.now().millisecondsSinceEpoch}',
                              senderId: 'me',
                              senderName: 'Aarav',
                              text: 'Voice note',
                              timestamp: 'Now',
                              isMe: true,
                              isVoiceNote: true,
                              voiceDuration: '0:04',
                            ),
                          );
                        });
                      },
                    ),
                  ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(_showEmojiTray ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined),
                      color: context.bc.textSecondary,
                      onPressed: () => setState(() => _showEmojiTray = !_showEmojiTray),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        onChanged: (_) => setState(() {}),
                        style: context.tt.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'Message securely...',
                          hintStyle: context.tt.bodyMedium,
                          filled: true,
                          fillColor: context.bc.bg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(BcTokens.rFull),
                            borderSide: BorderSide(color: context.bc.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(BcTokens.rFull),
                            borderSide: BorderSide(color: context.bc.border),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.attach_file_rounded),
                      color: context.bc.textSecondary,
                      onPressed: _openAttachments,
                    ),
                    IconButton(
                      icon: const Icon(Icons.camera_alt_outlined),
                      color: context.bc.textSecondary,
                      onPressed: _openAttachments,
                    ),
                    AnimatedSwitcher(
                      duration: BcTokens.fast,
                      child: hasText
                          ? CircleAvatar(
                              key: const ValueKey('send'),
                              backgroundColor: context.bc.accent,
                              child: IconButton(
                                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                                onPressed: _sendMessage,
                              ),
                            )
                          : CircleAvatar(
                              key: const ValueKey('mic'),
                              backgroundColor: _isRecording ? BcTokens.error : context.bc.elevated,
                              child: IconButton(
                                icon: Icon(
                                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                                  color: _isRecording ? Colors.white : context.bc.accent,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _isRecording = !_isRecording),
                              ),
                            ),
                    ),
                  ],
                ),
                if (_showEmojiTray)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 12,
                      children: ['😀', '🙏', '🔥', '❤️', '🔒', '🎉', '👍', '🇮🇳'].map((e) {
                        return GestureDetector(
                          onTap: () => setState(() => _msgCtrl.text += e),
                          child: Text(e, style: const TextStyle(fontSize: 24)),
                        );
                      }).toList(),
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

class _MessageBubble extends StatelessWidget {
  final ChatMessage msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    if (msg.isAnnouncement) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: context.bc.elevated,
            borderRadius: BorderRadius.circular(BcTokens.rFull),
          ),
          child: Text(msg.text, style: context.tt.bodySmall, textAlign: TextAlign.center),
        ),
      );
    }

    final align = msg.isMe ? Alignment.centerRight : Alignment.centerLeft;
    final bg = msg.isMe ? context.bc.bubbleOutgoing : context.bc.bubbleIncoming;
    final textColor = msg.isMe ? Colors.white : context.bc.textPrimary;
    final metaColor = msg.isMe ? Colors.white70 : context.bc.textSecondary;

    return Align(
      alignment: align,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(BcTokens.r16),
            topRight: const Radius.circular(BcTokens.r16),
            bottomLeft: Radius.circular(msg.isMe ? BcTokens.r16 : 4),
            bottomRight: Radius.circular(msg.isMe ? 4 : BcTokens.r16),
          ),
          border: msg.isMe ? null : Border.all(color: context.bc.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.replyToText != null)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: const Border(left: BorderSide(color: BcTokens.saffronAccent, width: 3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(msg.replyToSender ?? 'Reply', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: metaColor)),
                    Text(msg.replyToText!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: metaColor)),
                  ],
                ),
              ),
            if (msg.mediaLabel != null)
              Container(
                height: 110,
                width: 220,
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  gradient: BcTokens.brandGradient,
                  borderRadius: BorderRadius.circular(BcTokens.r12),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_rounded, color: Colors.white, size: 32),
                      const SizedBox(height: 4),
                      Text(msg.mediaLabel!, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            if (msg.isVoiceNote)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_circle_fill_rounded, color: textColor, size: 28),
                  const SizedBox(width: 8),
                  Container(width: 110, height: 4, decoration: BoxDecoration(color: metaColor, borderRadius: BorderRadius.circular(4))),
                  const SizedBox(width: 8),
                  Text(msg.voiceDuration ?? '0:15', style: TextStyle(color: textColor, fontSize: 12)),
                ],
              )
            else
              Text(msg.text, style: TextStyle(color: textColor, fontSize: 14, height: 1.4)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (msg.isEdited) ...[
                  Text('edited • ', style: TextStyle(color: metaColor, fontSize: 10.5)),
                ],
                Text(msg.timestamp, style: TextStyle(color: metaColor, fontSize: 10.5)),
                if (msg.isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    msg.status == DeliveryStatus.read ? Icons.done_all_rounded : Icons.done_rounded,
                    size: 14,
                    color: msg.status == DeliveryStatus.read ? BcTokens.saffronAccent : metaColor,
                  ),
                ],
              ],
            ),
            if (msg.reactions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 4,
                  children: msg.reactions
                      .map((r) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(BcTokens.rFull),
                            ),
                            child: Text(r, style: const TextStyle(fontSize: 12)),
                          ))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final v = ((_ctrl.value * 3 - i) % 3).clamp(0.0, 1.0);
            final alpha = 0.35 + (1 - (v - 0.5).abs() * 2).clamp(0.0, 1.0) * 0.65;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: context.bc.accent.withValues(alpha: alpha),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
