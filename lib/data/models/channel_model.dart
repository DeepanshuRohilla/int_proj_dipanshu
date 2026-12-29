/// Represents a Slack-style workspace channel.
class ChannelModel {
  final String id;
  final String name;
  final String description;
  final int unreadCount;
  final bool isPrivate;

  const ChannelModel({
    required this.id,
    required this.name,
    required this.description,
    this.unreadCount = 0,
    this.isPrivate = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'unreadCount': unreadCount,
        'isPrivate': isPrivate,
      };

  factory ChannelModel.fromJson(Map<String, dynamic> json) {
    return ChannelModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
      isPrivate: json['isPrivate'] as bool? ?? false,
    );
  }

  ChannelModel copyWith({
    String? id,
    String? name,
    String? description,
    int? unreadCount,
    bool? isPrivate,
  }) {
    return ChannelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      unreadCount: unreadCount ?? this.unreadCount,
      isPrivate: isPrivate ?? this.isPrivate,
    );
  }
}
