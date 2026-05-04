class EventItem {
  EventItem({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.start,
    required this.end,
    required this.imageUrl,
    this.isRegistered = false,
    this.notePhotoPath,
  });

  final int id;
  final String title;
  final String description;
  final String location;
  final DateTime start;
  final DateTime end;
  final String imageUrl;
  final bool isRegistered;
  final String? notePhotoPath;

  EventItem copyWith({
    bool? isRegistered,
    String? notePhotoPath,
  }) {
    return EventItem(
      id: id,
      title: title,
      description: description,
      location: location,
      start: start,
      end: end,
      imageUrl: imageUrl,
      isRegistered: isRegistered ?? this.isRegistered,
      notePhotoPath: notePhotoPath ?? this.notePhotoPath,
    );
  }

  factory EventItem.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt() ?? 0;
    final startValue = _readString(json, ['start', 'startAt', 'start_at']);
    final endValue = _readString(json, ['end', 'endAt', 'end_at']);
    final start = DateTime.tryParse(startValue) ?? DateTime.now();
    return EventItem(
      id: id,
      title: json['title'] as String? ?? 'Campus Event',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      start: start,
      end: DateTime.tryParse(endValue) ?? start.add(const Duration(hours: 2)),
      imageUrl: _readString(json, ['imageUrl', 'image_url']),
      isRegistered: json['isRegistered'] as bool? ?? json['is_registered'] == 1,
      notePhotoPath: _readNullableString(
        json,
        ['notePhotoPath', 'note_photo_path'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'start': start.toIso8601String(),
      'end': end.toIso8601String(),
      'imageUrl': imageUrl,
      'isRegistered': isRegistered,
      'notePhotoPath': notePhotoPath,
    };
  }

  factory EventItem.fromCache(Map<String, dynamic> json) {
    return EventItem.fromJson(json);
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    return _readNullableString(json, keys) ?? '';
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }
}
