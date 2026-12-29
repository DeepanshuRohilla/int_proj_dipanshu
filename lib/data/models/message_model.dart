/// Represents a single message inside a channel or direct message thread.
class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final int senderColorValue;
  final String content;
  final DateTime timestamp;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.senderColorValue,
    required this.content,
    required this.timestamp,
  });

  /// Returns 1-2 uppercase initials for the sender avatar.
  String get senderInitials {
    final parts = senderName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'senderId': senderId,
        'senderName': senderName,
        'senderColorValue': senderColorValue,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      senderColorValue: json['senderColorValue'] as int? ?? 0xFF1164A3,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
