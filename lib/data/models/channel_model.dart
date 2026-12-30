/// Represents a Slack-style workspace channel.
class ChannelModel {
  final String id;
  final String name;
  final String description;
  final int unreadCount;

  const ChannelModel({
    required this.id,
    required this.name,
    required this.description,
    this.unreadCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'unreadCount': unreadCount,
      };

  factory ChannelModel.fromJson(Map<String, dynamic> json) {
    return ChannelModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  ChannelModel copyWith({
    String? id,
    String? name,
    String? description,
    int? unreadCount,
  }) {
    return ChannelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
