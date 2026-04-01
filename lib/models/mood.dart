class Mood {
  final String id;
  final String userId;
  final String userName;
  final String emoji;
  final String moodText;
  final DateTime date;
  final double? latitude;
  final double? longitude;

  Mood({
    required this.id,
    required this.userId,
    required this.userName,
    required this.emoji,
    required this.moodText,
    required this.date,
    this.latitude,
    this.longitude,
  });

  factory Mood.fromJson(Map<String, dynamic> json) {
    return Mood(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String? ?? 'Unknown',
      emoji: json['emoji'] as String,
      moodText: json['mood_text'] as String,
      date: DateTime.parse(json['date'] as String),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'user_name': userName,
        'emoji': emoji,
        'mood_text': moodText,
        'date': date.toIso8601String().substring(0, 10),
        'latitude': latitude,
        'longitude': longitude,
      };
}
