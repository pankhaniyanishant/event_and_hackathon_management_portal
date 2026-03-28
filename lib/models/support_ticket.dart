class SupportTicket {
  final String id;
  final String userId; // Participant or Judge
  final String userName;
  final String subject;
  final String description;
  final DateTime createdAt;
  final List<SupportMessage> messages;
  bool isResolved;

  SupportTicket({
    required this.id,
    required this.userId,
    required this.userName,
    required this.subject,
    required this.description,
    required this.createdAt,
    this.messages = const [],
    this.isResolved = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'subject': subject,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'messages': messages.map((m) => m.toMap()).toList(),
      'isResolved': isResolved,
    };
  }

  factory SupportTicket.fromMap(Map<String, dynamic> map, String id) {
    return SupportTicket(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      subject: map['subject'] ?? '',
      description: map['description'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      messages: (map['messages'] as List? ?? [])
          .map((m) => SupportMessage.fromMap(m))
          .toList(),
      isResolved: map['isResolved'] ?? false,
    );
  }
}

class SupportMessage {
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;

  SupportMessage({
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SupportMessage.fromMap(Map<String, dynamic> map) {
    return SupportMessage(
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      content: map['content'] ?? '',
      timestamp: map['timestamp'] != null ? DateTime.parse(map['timestamp']) : DateTime.now(),
    );
  }
}
