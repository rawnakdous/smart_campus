import 'announcement.dart';
import 'event_item.dart';
import 'timetable_item.dart';

class CampusBundle {
  CampusBundle({
    required this.announcements,
    required this.events,
    required this.timetable,
    required this.fetchedAt,
    this.fromCache = false,
  });

  final List<Announcement> announcements;
  final List<EventItem> events;
  final List<TimetableItem> timetable;
  final DateTime fetchedAt;
  final bool fromCache;

  bool get isEmpty =>
      announcements.isEmpty && events.isEmpty && timetable.isEmpty;
}

