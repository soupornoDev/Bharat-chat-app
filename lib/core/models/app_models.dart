import 'package:flutter/material.dart';

enum DeliveryStatus { sending, sent, delivered, read }

enum CallType { voice, video }

enum CallDirection { incoming, outgoing, missed }

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final String timestamp;
  final bool isMe;
  final DeliveryStatus status;
  final String? replyToText;
  final String? replyToSender;
  final List<String> reactions;
  final String? mediaLabel;
  final bool isVoiceNote;
  final String? voiceDuration;
  final bool isEdited;
  final bool isAnnouncement;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.status = DeliveryStatus.read,
    this.replyToText,
    this.replyToSender,
    List<String>? reactions,
    this.mediaLabel,
    this.isVoiceNote = false,
    this.voiceDuration,
    this.isEdited = false,
    this.isAnnouncement = false,
  }) : reactions = reactions ?? [];
}

class ChatThread {
  final String id;
  final String name;
  final String handle;
  final String lastMessage;
  final String timestamp;
  final int unreadCount;
  final bool isOnline;
  final bool isPinned;
  final bool isArchived;
  final bool isGroup;
  final int memberCount;
  final Color avatarColor;
  final List<ChatMessage> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.handle,
    required this.lastMessage,
    required this.timestamp,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isGroup = false,
    this.memberCount = 2,
    required this.avatarColor,
    required this.messages,
  });
}

class ContactItem {
  final String id;
  final String name;
  final String username;
  final String bio;
  final bool isOnline;
  final String lastSeen;
  final Color color;

  const ContactItem({
    required this.id,
    required this.name,
    required this.username,
    required this.bio,
    required this.isOnline,
    required this.lastSeen,
    required this.color,
  });
}

class StatusUpdate {
  final String id;
  final String authorName;
  final String timeAgo;
  final String expiresIn;
  final String caption;
  final Color bgColor;
  final bool isViewed;
  final bool isMine;

  const StatusUpdate({
    required this.id,
    required this.authorName,
    required this.timeAgo,
    required this.expiresIn,
    required this.caption,
    required this.bgColor,
    this.isViewed = false,
    this.isMine = false,
  });
}

class BroadcastChannel {
  final String id;
  final String name;
  final String category;
  final String subscribers;
  final String latestPost;
  final String timestamp;
  bool isFollowed;
  final bool isFeatured;
  final Color color;
  final String? pollQuestion;
  final List<String> pollOptions;
  final List<int> pollVotes;

  BroadcastChannel({
    required this.id,
    required this.name,
    required this.category,
    required this.subscribers,
    required this.latestPost,
    required this.timestamp,
    this.isFollowed = false,
    this.isFeatured = false,
    required this.color,
    this.pollQuestion,
    this.pollOptions = const [],
    List<int>? pollVotes,
  }) : pollVotes = pollVotes ?? [];
}

class CallRecord {
  final String id;
  final String contactName;
  final Color avatarColor;
  final CallType type;
  final CallDirection direction;
  final String duration;
  final String timestamp;

  const CallRecord({
    required this.id,
    required this.contactName,
    required this.avatarColor,
    required this.type,
    required this.direction,
    required this.duration,
    required this.timestamp,
  });
}

class LinkedDeviceItem {
  final String id;
  final String name;
  final String platform;
  final String lastActive;
  final bool isCurrent;
  final bool isOnline;

  const LinkedDeviceItem({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastActive,
    this.isCurrent = false,
    this.isOnline = true,
  });
}

class BcMockData {
  BcMockData._();

  static String currentUserName = 'Aarav Sharma';
  static String currentUserHandle = '@aarav_sharma';
  static String currentUserBio = 'Privacy advocate • Building for Bharat';
  static String currentUserPhone = '+91 98765 ••••10';

  static final List<ChatThread> chats = [
    ChatThread(
      id: 'c1',
      name: 'Ananya Verma',
      handle: '@ananya.v',
      lastMessage: 'Verified the safety number! Keys match 100%.',
      timestamp: '10:42 AM',
      unreadCount: 2,
      isOnline: true,
      isPinned: true,
      avatarColor: const Color(0xFF8B5CF6),
      messages: [
        ChatMessage(
          id: 'm1',
          senderId: 'ananya',
          senderName: 'Ananya Verma',
          text: 'Hey Aarav, did you switch the project channel to Bharat Chat?',
          timestamp: '10:38 AM',
          isMe: false,
        ),
        ChatMessage(
          id: 'm2',
          senderId: 'me',
          senderName: 'Aarav',
          text: 'Yes! End-to-end encrypted by default and zero metadata retention.',
          timestamp: '10:40 AM',
          isMe: true,
          status: DeliveryStatus.read,
          reactions: ['🔒', '🔥'],
        ),
        ChatMessage(
          id: 'm3',
          senderId: 'ananya',
          senderName: 'Ananya Verma',
          text: 'Verified the safety number! Keys match 100%.',
          timestamp: '10:42 AM',
          isMe: false,
          replyToSender: 'Aarav',
          replyToText: 'Yes! End-to-end encrypted by default...',
        ),
      ],
    ),
    ChatThread(
      id: 'c2',
      name: 'Bharat Design Guild',
      handle: '148 members',
      lastMessage: 'Rohan: Shared the updated Poppins tokens & icons',
      timestamp: '9:55 AM',
      unreadCount: 5,
      isOnline: true,
      isPinned: true,
      isGroup: true,
      memberCount: 148,
      avatarColor: const Color(0xFF6366F1),
      messages: [
        ChatMessage(
          id: 'g1',
          senderId: 'admin',
          senderName: 'System',
          text: 'Meera pinned the Q4 Design System Specification.',
          timestamp: '9:10 AM',
          isMe: false,
          isAnnouncement: true,
        ),
        ChatMessage(
          id: 'g2',
          senderId: 'rohan',
          senderName: 'Rohan Nair',
          text: '@aarav_sharma Shared the updated Poppins tokens & icons for Dark Navy & Light themes.',
          timestamp: '9:55 AM',
          isMe: false,
          reactions: ['👏', '💜'],
        ),
      ],
    ),
    ChatThread(
      id: 'c3',
      name: 'Vikramaditya Rao',
      handle: '@vikram_rao',
      lastMessage: 'Voice note (0:24)',
      timestamp: 'Yesterday',
      unreadCount: 0,
      isOnline: false,
      avatarColor: const Color(0xFF10B981),
      messages: [
        ChatMessage(
          id: 'v1',
          senderId: 'vikram',
          senderName: 'Vikramaditya Rao',
          text: 'Voice note',
          timestamp: 'Yesterday',
          isMe: false,
          isVoiceNote: true,
          voiceDuration: '0:24',
        ),
      ],
    ),
    ChatThread(
      id: 'c4',
      name: 'Priya Menon',
      handle: '@priya_m',
      lastMessage: 'Let’s hop on a quick video call at 5 PM.',
      timestamp: 'Yesterday',
      unreadCount: 0,
      isOnline: true,
      avatarColor: const Color(0xFFF59E0B),
      messages: [
        ChatMessage(
          id: 'p1',
          senderId: 'priya',
          senderName: 'Priya Menon',
          text: 'Let’s hop on a quick video call at 5 PM.',
          timestamp: 'Yesterday',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'c5',
      name: 'Bengaluru Founders',
      handle: '42 members',
      lastMessage: 'Archived summary notes attached.',
      timestamp: 'Mon',
      unreadCount: 0,
      isArchived: true,
      isGroup: true,
      memberCount: 42,
      avatarColor: const Color(0xFF3B82F6),
      messages: [
        ChatMessage(
          id: 'a1',
          senderId: 'kabir',
          senderName: 'Kabir Das',
          text: 'Archived summary notes attached.',
          timestamp: 'Mon',
          isMe: false,
        ),
      ],
    ),
  ];

  static const List<ContactItem> contacts = [
    ContactItem(id: 'u1', name: 'Ananya Verma', username: '@ananya.v', bio: 'Security Architect', isOnline: true, lastSeen: 'Online', color: Color(0xFF8B5CF6)),
    ContactItem(id: 'u2', name: 'Devika Iyer', username: '@devika_iyer', bio: 'Product Lead • Chennai', isOnline: true, lastSeen: 'Online', color: Color(0xFFEC4899)),
    ContactItem(id: 'u3', name: 'Kabir Das', username: '@kabir_d', bio: 'Cryptography & Rust', isOnline: false, lastSeen: '2h ago', color: Color(0xFF3B82F6)),
    ContactItem(id: 'u4', name: 'Meera Krishnan', username: '@meera_k', bio: 'UI Systems Engineer', isOnline: true, lastSeen: 'Online', color: Color(0xFF14B8A6)),
    ContactItem(id: 'u5', name: 'Priya Menon', username: '@priya_m', bio: 'Available', isOnline: true, lastSeen: 'Online', color: Color(0xFFF59E0B)),
    ContactItem(id: 'u6', name: 'Rohan Nair', username: '@rohan_nair', bio: 'Flutter & Motion', isOnline: false, lastSeen: '15m ago', color: Color(0xFF6366F1)),
    ContactItem(id: 'u7', name: 'Vikramaditya Rao', username: '@vikram_rao', bio: 'Privacy first.', isOnline: false, lastSeen: 'Yesterday', color: Color(0xFF10B981)),
  ];

  static const List<StatusUpdate> statuses = [
    StatusUpdate(id: 's1', authorName: 'Ananya Verma', timeAgo: '14m ago', expiresIn: '23h 46m left', caption: 'Testing Bharat Chat E2EE audio clarity from Bengaluru 🚀', bgColor: Color(0xFF6366F1)),
    StatusUpdate(id: 's2', authorName: 'Rohan Nair', timeAgo: '1h ago', expiresIn: '22h 50m left', caption: 'Midnight dark navy theme looks crisp on OLED!', bgColor: Color(0xFF8B5CF6)),
    StatusUpdate(id: 's3', authorName: 'Priya Menon', timeAgo: '4h ago', expiresIn: '19h 40m left', caption: 'Evening chai & encrypted sync across Mac + Android ☕', bgColor: Color(0xFF10B981), isViewed: true),
    StatusUpdate(id: 's4', authorName: 'Devika Iyer', timeAgo: '9h ago', expiresIn: '14h 12m left', caption: 'Privacy is a fundamental right.', bgColor: Color(0xFF3B82F6), isViewed: true),
  ];

  static final List<BroadcastChannel> channels = [
    BroadcastChannel(
      id: 'ch1',
      name: 'Bharat Chat Official',
      category: 'Announcements',
      subscribers: '1.4M subscribers',
      latestPost: 'v2.4 introduces seamless 4-device encrypted sync & adaptive tablet mode.',
      timestamp: '11:05 AM',
      isFollowed: true,
      isFeatured: true,
      color: const Color(0xFF8B5CF6),
      pollQuestion: 'Which privacy feature matters most to you?',
      pollOptions: ['Disappearing Messages', 'Biometric App Lock', 'Zero Metadata Sync'],
      pollVotes: [48, 31, 65],
    ),
    BroadcastChannel(
      id: 'ch2',
      name: 'India Tech Pulse',
      category: 'Technology',
      subscribers: '482K subscribers',
      latestPost: 'Open-source encryption standards gain momentum across digital public infra.',
      timestamp: '9:20 AM',
      isFollowed: true,
      isFeatured: true,
      color: const Color(0xFF6366F1),
    ),
    BroadcastChannel(
      id: 'ch3',
      name: 'Privacy Weekly',
      category: 'Security',
      subscribers: '215K subscribers',
      latestPost: 'How to verify cryptographic safety numbers with your close contacts.',
      timestamp: 'Yesterday',
      isFollowed: false,
      isFeatured: true,
      color: const Color(0xFF10B981),
    ),
  ];

  static const List<CallRecord> callHistory = [
    CallRecord(id: 'cl1', contactName: 'Ananya Verma', avatarColor: Color(0xFF8B5CF6), type: CallType.video, direction: CallDirection.incoming, duration: '12m 40s', timestamp: 'Today, 10:15 AM'),
    CallRecord(id: 'cl2', contactName: 'Vikramaditya Rao', avatarColor: Color(0xFF10B981), type: CallType.voice, direction: CallDirection.missed, duration: 'Missed', timestamp: 'Today, 8:50 AM'),
    CallRecord(id: 'cl3', contactName: 'Priya Menon', avatarColor: Color(0xFFF59E0B), type: CallType.video, direction: CallDirection.outgoing, duration: '28m 12s', timestamp: 'Yesterday, 6:30 PM'),
    CallRecord(id: 'cl4', contactName: 'Rohan Nair', avatarColor: Color(0xFF6366F1), type: CallType.voice, direction: CallDirection.incoming, duration: '4m 05s', timestamp: 'Yesterday, 2:10 PM'),
  ];

  static final List<LinkedDeviceItem> linkedDevices = [
    const LinkedDeviceItem(id: 'd1', name: 'Vivo 1820 (This Phone)', platform: 'Android 14', lastActive: 'Active now', isCurrent: true, isOnline: true),
    const LinkedDeviceItem(id: 'd2', name: 'Bharat Chat Desktop', platform: 'Windows 11', lastActive: 'Active 4m ago', isOnline: true),
    const LinkedDeviceItem(id: 'd3', name: 'MacBook Pro M3', platform: 'macOS Sequoia', lastActive: 'Yesterday, 9:40 PM', isOnline: false),
  ];
}
