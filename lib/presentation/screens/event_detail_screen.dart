import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../app/app_scope.dart';
import '../../core/utils/content_localizer.dart';
import '../../core/utils/time_utils.dart';
import '../controller/app_controller.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({required this.eventId, super.key});

  final int eventId;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final language = controller.value.language;
    final events = controller.value.events;
    int? index;
    for (var i = 0; i < events.length; i++) {
      if (events[i].id == eventId) {
        index = i;
        break;
      }
    }
    final event = index == null ? null : events[index];

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: Text(ContentLocalizer.tr('Event Details', language))),
        body: Center(
          child: Text(ContentLocalizer.tr('Event not found.', language)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF081C45),
      appBar: AppBar(
        backgroundColor: const Color(0xFF081C45),
        foregroundColor: Colors.white,
        title: const Text(''),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                event.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF112F60),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F8EF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        dayRange(event.start, event.end),
                        style: const TextStyle(
                          color: Color(0xFF2FA765),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      event.isRegistered
                          ? ContentLocalizer.tr('Registered', language)
                          : ContentLocalizer.tr('Open', language),
                      style: TextStyle(
                        color: event.isRegistered
                            ? const Color(0xFF2FA765)
                            : const Color(0xFF57759D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ContentLocalizer.eventTitle(event.title, language),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C263B),
                  ),
                ),
                Text(
                  ContentLocalizer.tr(event.location, language),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF77819A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ContentLocalizer.tr('About', language),
                  style: const TextStyle(
                    color: Color(0xFF1C263B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ContentLocalizer.eventDescription(event.description, language),
                  style: const TextStyle(
                    color: Color(0xFF55627E),
                    fontSize: 13.6,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ContentLocalizer.tr('Schedule', language),
                  style: const TextStyle(
                    color: Color(0xFF1C263B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                _ScheduleRow(
                  day: ContentLocalizer.tr('Day 1 - Workshops', language),
                  date: event.start,
                ),
                _ScheduleRow(
                  day: ContentLocalizer.tr('Day 2 - Competitions', language),
                  date: event.start.add(const Duration(days: 1)),
                ),
                _ScheduleRow(
                  day: ContentLocalizer.tr('Day 3 - Talks & Closing', language),
                  date: event.start.add(const Duration(days: 2)),
                ),
                const SizedBox(height: 12),
                Text(
                  ContentLocalizer.tr('Event Notes', language),
                  style: const TextStyle(
                    color: Color(0xFF1C263B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (event.notePhotoPath != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(event.notePhotoPath!),
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _PhotoPlaceholder(
                        message: ContentLocalizer.tr(
                          'The saved photo could not be opened.',
                          language,
                        ),
                      ),
                    ),
                  )
                else
                  _PhotoPlaceholder(
                    message: ContentLocalizer.tr(
                      'Attach a photo to your event notes.',
                      language,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _attachPhoto(
                          context,
                          source: ImageSource.camera,
                        ),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(ContentLocalizer.tr('Camera', language)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _attachPhoto(
                          context,
                          source: ImageSource.gallery,
                        ),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(ContentLocalizer.tr('Gallery', language)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF26C9C7), Color(0xFF3AC75C)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton(
                onPressed: () => controller.toggleEventRegistration(event.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  event.isRegistered
                      ? ContentLocalizer.tr('Unregister', language)
                      : ContentLocalizer.tr('Register Now', language),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _attachPhoto(
    BuildContext context, {
    required ImageSource source,
  }) async {
    final controller = AppScope.of(context);
    final before = _notePhotoPathForCurrentEvent(controller);

    await controller.attachEventPhoto(eventId: eventId, source: source);

    if (!context.mounted) {
      return;
    }
    final state = controller.value;
    final after = _notePhotoPathForCurrentEvent(controller);
    final error = state.errorMessage;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          after != null && after != before
              ? 'Photo attached to this event.'
              : error?.replaceFirst('Exception: ', '') ?? 'No photo attached.',
        ),
      ),
    );
  }

  String? _notePhotoPathForCurrentEvent(AppController controller) {
    for (final event in controller.value.events) {
      if (event.id == eventId) {
        return event.notePhotoPath;
      }
    }
    return null;
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCED6E4)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.photo_camera_back_outlined,
            color: Color(0xFF7A879F),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF7A879F)),
          ),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.day, required this.date});

  final String day;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              day,
              style: const TextStyle(
                color: Color(0xFF29344C),
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
          Text(
            DateFormat('MMM d').format(date),
            style: const TextStyle(
              color: Color(0xFF6A7691),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
