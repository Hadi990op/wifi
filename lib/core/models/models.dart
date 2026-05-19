class UserProfile {
  final String id;
  final String username;
  final String avatarEmoji;

  const UserProfile({
    required this.id,
    required this.username,
    required this.avatarEmoji,
  });
}

class ChatThread {
  final String id;
  final String title;
  final bool isGroup;
  final String lastMessage;
  final DateTime updatedAt;
  final int unreadCount;

  const ChatThread({
    required this.id,
    required this.title,
    required this.isGroup,
    required this.lastMessage,
    required this.updatedAt,
    required this.unreadCount,
  });
}

class ChatMessage {
  final String id;
  final String threadId;
  final String sender;
  final String body;
  final DateTime createdAt;
  final bool isMine;
  final bool isDelivered;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.sender,
    required this.body,
    required this.createdAt,
    required this.isMine,
    required this.isDelivered,
    required this.isRead,
  });
}

class NearbyPeer {
  final String id;
  final String name;
  final int signalStrength;
  final int hops;

  const NearbyPeer({
    required this.id,
    required this.name,
    required this.signalStrength,
    required this.hops,
  });
}
