import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/content_localizer.dart';
import '../../data/models/event_item.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.language,
    required this.onTap,
    required this.onRegisterTap,
    super.key,
  });

  final EventItem event;
  final String language;
  final VoidCallback onTap;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd MMM yyyy').format(event.start);
    final time =
        '${DateFormat('h:mm a').format(event.start)} - ${DateFormat('h:mm a').format(event.end)}';

    return Material(
      color: const Color(0xFF143062),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 8.5,
                  child: Image.network(
                    event.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF0F244F),
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                ContentLocalizer.eventTitle(event.title, language),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 6),
              _line(Icons.calendar_month_rounded, date),
              _line(Icons.schedule_rounded, time),
              _line(
                Icons.place_rounded,
                ContentLocalizer.tr(event.location, language),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: event.isRegistered
                        ? const Color(0xFF3C4963)
                        : const Color(0xFF2FB96F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    minimumSize: const Size(98, 34),
                  ),
                  onPressed: onRegisterTap,
                  child: Text(
                    event.isRegistered
                        ? ContentLocalizer.tr('Joined', language)
                        : ContentLocalizer.tr('Register', language),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
