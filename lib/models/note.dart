class StickyNote {
  final String id;
  final String userId;
  final String content;
  final String color;
  final DateTime createdAt;

  StickyNote({
    required this.id,
    required this.userId,
    required this.content,
    required this.color,
    required this.createdAt,
  });

  factory StickyNote.fromJson(Map<String, dynamic> json) {
    return StickyNote(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      color: json['color'] as String? ?? '#B16CEA',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  bool get isPrivate => color.startsWith('self:');
  String get actualColor => color.contains(':') ? color.split(':')[1] : color;

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'content': content,
        'color': color,
        'created_at': createdAt.toIso8601String(),
      };
}
