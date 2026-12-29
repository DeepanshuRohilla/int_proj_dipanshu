/// Online availability status for workspace members.
enum UserStatus { online, away, offline }

/// Represents an authenticated user or a direct message contact.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String title;
  final int avatarColorValue;
  final UserStatus status;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.title = 'Team Member',
    required this.avatarColorValue,
    this.status = UserStatus.online,
  });

  /// Returns 1-2 uppercase initials for avatar placeholders.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'title': title,
        'avatarColorValue': avatarColorValue,
        'status': status.name,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? UserStatus.online.name;
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      title: json['title'] as String? ?? 'Team Member',
      avatarColorValue: json['avatarColorValue'] as int? ?? 0xFF1164A3,
      status: UserStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => UserStatus.online,
      ),
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? title,
    int? avatarColorValue,
    UserStatus? status,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      title: title ?? this.title,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      status: status ?? this.status,
    );
  }
}
