import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/content_localizer.dart';
import '../widgets/offline_banner.dart';
import '../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  bool _showUpcoming = true;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;
    final language = state.language;
    final events = _showUpcoming
        ? controller.upcomingEvents
        : controller.registeredEvents;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF081A44), Color(0xFF0C2A61)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                child: Row(
                  children: [
                    Text(
                      ContentLocalizer.tr('Events', language),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.search_rounded, color: Colors.white, size: 22),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF10295A),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _EventTabButton(
                          selected: _showUpcoming,
                          label: ContentLocalizer.tr('Upcoming', language),
                          onTap: () => setState(() => _showUpcoming = true),
                        ),
                      ),
                      Expanded(
                        child: _EventTabButton(
                          selected: !_showUpcoming,
                          label: ContentLocalizer.tr('My Events', language),
                          onTap: () => setState(() => _showUpcoming = false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (state.isOfflineBannerVisible)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: OfflineBanner(
                    message: state.offlineMode
                        ? ContentLocalizer.tr(
                            'Offline mode active: showing cached events.',
                            language,
                          )
                        : ContentLocalizer.tr(
                            'No connection. Showing cached events.',
                            language,
                          ),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.refreshCampusData,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return EventCard(
                        event: event,
                        language: language,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.eventDetail,
                            arguments: event.id,
                          );
                        },
                        onRegisterTap: () async {
                          await controller.toggleEventRegistration(event.id);
                          if (!context.mounted) {
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                event.isRegistered
                                    ? ContentLocalizer.tr(
                                        'Removed from My Events.',
                                        language,
                                      )
                                    : ContentLocalizer.tr(
                                        'Added to My Events.',
                                        language,
                                      ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemCount: events.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventTabButton extends StatelessWidget {
  const _EventTabButton({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1E3E75) : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(selected ? 1 : 0.72),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
