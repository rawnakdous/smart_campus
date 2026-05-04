class TimetableItem {
  TimetableItem({
    required this.id,
    required this.course,
    required this.room,
    required this.start,
    required this.end,
    required this.lecturer,
  });

  final int id;
  final String course;
  final String room;
  final DateTime start;
  final DateTime end;
  final String lecturer;

  factory TimetableItem.fromJson(Map<String, dynamic> json) {
    final startValue = _readString(json, ['start', 'startAt', 'start_at']);
    final endValue = _readString(json, ['end', 'endAt', 'end_at']);
    return TimetableItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      course: json['course'] as String? ?? '',
      room: json['room'] as String? ?? '',
      start: DateTime.tryParse(startValue) ?? DateTime.now(),
      end: DateTime.tryParse(endValue) ?? DateTime.now(),
      lecturer: json['lecturer'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course': course,
      'room': room,
      'start': start.toIso8601String(),
      'end': end.toIso8601String(),
      'lecturer': lecturer,
    };
  }

  factory TimetableItem.fromCache(Map<String, dynamic> json) {
    return TimetableItem.fromJson(json);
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
