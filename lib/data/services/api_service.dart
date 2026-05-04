import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_config.dart';
import '../models/announcement.dart';
import '../models/campus_bundle.dart';
import '../models/event_item.dart';
import '../models/timetable_item.dart';
import 'auth_service.dart';

class ApiService {
  ApiService({
    required AuthService authService,
    http.Client? client,
  }) : _authService = authService,
       _client = client ?? http.Client();

  final AuthService _authService;
  final http.Client _client;
  String get _base => ApiConfig.baseUrl;

  Future<CampusBundle> fetchDashboard() async {
    final response = await _get('/api/campus');
    final announcements = (response['announcements'] as List<dynamic>? ?? [])
        .map((item) => Announcement.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final events = (response['events'] as List<dynamic>? ?? [])
        .map((item) => EventItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final timetable = (response['timetable'] as List<dynamic>? ?? [])
        .map((item) => TimetableItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    return CampusBundle(
      announcements: announcements,
      events: events,
      timetable: timetable,
      fetchedAt:
          DateTime.tryParse(response['fetchedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Future<List<Announcement>> fetchAnnouncements() async {
    final response = await _get('/api/announcements');
    final payload =
        (response['data'] as List<dynamic>?) ??
        (response['items'] as List<dynamic>?) ??
        [];
    return payload
        .map((item) => Announcement.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<EventItem>> fetchEvents() async {
    final response = await _get('/api/events');
    final payload =
        (response['data'] as List<dynamic>?) ??
        (response['items'] as List<dynamic>?) ??
        [];
    return payload
        .map((item) => EventItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<TimetableItem>> fetchTimetable() async {
    final response = await _get('/api/timetable');
    final payload =
        (response['data'] as List<dynamic>?) ??
        (response['items'] as List<dynamic>?) ??
        [];
    return payload
        .map((item) => TimetableItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  Future<Announcement> setAnnouncementPinned(int id, bool pinned) async {
    final response = await _patch('/api/announcements/$id/pin', {
      'isPinned': pinned,
    });
    return Announcement.fromJson(response);
  }

  Future<EventItem> setEventRegistration(
    int id,
    bool registered, {
    String? notePhotoPath,
  }) async {
    final response = await _patch('/api/events/$id/registration', {
      'registered': registered,
      'notePhotoPath': notePhotoPath,
    });
    return EventItem.fromJson(response);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final token = await _authService.readToken();
    final response = await _client
        .get(
          Uri.parse('$_base$path'),
          headers: _headers(token),
        )
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _patch(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await _authService.readToken();
    final response = await _client
        .patch(
          Uri.parse('$_base$path'),
          headers: _headers(token),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    return _decode(response);
  }

  Map<String, String> _headers(String? token) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    }
    final payload = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};
    throw Exception(payload['message'] as String? ?? 'Network request failed.');
  }
}
