import '../models/campus_bundle.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class CampusRepository {
  CampusRepository({
    required ApiService apiService,
    required CacheService cacheService,
  })  : _apiService = apiService,
        _cacheService = cacheService;

  final ApiService _apiService;
  final CacheService _cacheService;

  Future<CampusBundle> fetchCampusBundle({required bool useNetwork}) async {
    if (useNetwork) {
      try {
        final bundle = await _apiService.fetchDashboard();
        await _cacheService.saveBundle(bundle);
        return bundle;
      } catch (_) {
        final cached = await _cacheService.loadBundle();
        if (cached != null) {
          return cached;
        }
        rethrow;
      }
    }

    final cached = await _cacheService.loadBundle();
    return cached ??
        CampusBundle(
          announcements: const [],
          events: const [],
          timetable: const [],
          fetchedAt: DateTime.now(),
          fromCache: true,
        );
  }

  Future<void> persistBundle(CampusBundle bundle) {
    return _cacheService.saveBundle(bundle);
  }

  Future<CampusBundle?> loadCachedBundle() {
    return _cacheService.loadBundle();
  }

  Future<void> setAnnouncementPinned(int id, bool pinned) async {
    final cached = await _cacheService.loadBundle();
    final updatedAnnouncement = await _apiService.setAnnouncementPinned(id, pinned);
    if (cached == null) {
      return;
    }

    final announcements = cached.announcements.map((item) {
      return item.id == id ? updatedAnnouncement : item;
    }).toList();

    await _cacheService.saveBundle(
      CampusBundle(
        announcements: announcements,
        events: cached.events,
        timetable: cached.timetable,
        fetchedAt: DateTime.now(),
      ),
    );
  }

  Future<void> setEventRegistration(
    int id,
    bool registered, {
    String? notePhotoPath,
  }) async {
    final cached = await _cacheService.loadBundle();
    final updatedEvent = await _apiService.setEventRegistration(
      id,
      registered,
      notePhotoPath: notePhotoPath,
    );
    if (cached == null) {
      return;
    }

    final events = cached.events.map((item) {
      return item.id == id ? updatedEvent : item;
    }).toList();

    await _cacheService.saveBundle(
      CampusBundle(
        announcements: cached.announcements,
        events: events,
        timetable: cached.timetable,
        fetchedAt: DateTime.now(),
      ),
    );
  }
}
