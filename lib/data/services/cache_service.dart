import 'package:hive_flutter/hive_flutter.dart';

import '../models/announcement.dart';
import '../models/campus_bundle.dart';
import '../models/event_item.dart';
import '../models/timetable_item.dart';

class CacheService {
  static const String _boxName = 'campus_cache';

  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  Box<dynamic> get _box => Hive.box<dynamic>(_boxName);

  Future<void> saveBundle(CampusBundle bundle) async {
    await _box.put(
      'announcements',
      bundle.announcements.map((e) => e.toJson()).toList(),
    );
    await _box.put('events', bundle.events.map((e) => e.toJson()).toList());
    await _box.put(
      'timetable',
      bundle.timetable.map((e) => e.toJson()).toList(),
    );
    await _box.put('last_sync', bundle.fetchedAt.toIso8601String());
  }

  Future<CampusBundle?> loadBundle() async {
    final announcementsRaw = _box.get('announcements') as List<dynamic>?;
    final eventsRaw = _box.get('events') as List<dynamic>?;
    final timetableRaw = _box.get('timetable') as List<dynamic>?;

    if (announcementsRaw == null && eventsRaw == null && timetableRaw == null) {
      return null;
    }

    final announcements = (announcementsRaw ?? <dynamic>[])
        .map((raw) => Announcement.fromCache(Map<String, dynamic>.from(raw)))
        .toList();
    final events = (eventsRaw ?? <dynamic>[])
        .map((raw) => EventItem.fromCache(Map<String, dynamic>.from(raw)))
        .toList();
    final timetable = (timetableRaw ?? <dynamic>[])
        .map((raw) => TimetableItem.fromCache(Map<String, dynamic>.from(raw)))
        .toList();
    final lastSyncString = _box.get('last_sync') as String?;

    return CampusBundle(
      announcements: announcements,
      events: events,
      timetable: timetable,
      fetchedAt: DateTime.tryParse(lastSyncString ?? '') ?? DateTime.now(),
      fromCache: true,
    );
  }
}

