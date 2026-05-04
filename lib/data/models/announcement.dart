class Announcement {
  Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.createdAt,
    this.isPinned = false,
  });

  final int id;
  final String title;
  final String body;
  final String category;
  final DateTime createdAt;
  final bool isPinned;

  Announcement copyWith({
    int? id,
    String? title,
    String? body,
    String? category,
    DateTime? createdAt,
    bool? isPinned,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt() ?? 0;
    final createdAtValue =
        _readString(json, ['createdAt', 'created_at']);
    return Announcement(
      id: id,
      title: json['title'] as String? ?? 'Campus Update',
      body: json['body'] as String? ?? 'Campus information update.',
      category: json['category'] as String? ?? 'General',
      createdAt: DateTime.tryParse(createdAtValue) ?? DateTime.now(),
      isPinned: json['isPinned'] as bool? ?? json['is_pinned'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'isPinned': isPinned,
    };
  }

  factory Announcement.fromCache(Map<String, dynamic> json) {
    return Announcement.fromJson(json);
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }
}
