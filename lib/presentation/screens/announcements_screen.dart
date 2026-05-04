import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/utils/content_localizer.dart';
import '../widgets/offline_banner.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;
    final language = state.language;

    final category = state.announcementCategory;
    final announcements = state.announcements.where((announcement) {
      if (category == 'Pinned') {
        return announcement.isPinned;
      }
      if (category == 'All') {
        return true;
      }
      return announcement.category == category;
    }).toList()
      ..sort((a, b) {
        if (a.isPinned && !b.isPinned) {
          return -1;
        }
        if (!a.isPinned && b.isPinned) {
          return 1;
        }
        return b.createdAt.compareTo(a.createdAt);
      });

    return Scaffold(
      backgroundColor: const Color(0xFF0D1E4A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1E4A),
        foregroundColor: Colors.white,
        title: Text(
          ContentLocalizer.tr('Announcements', language),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.isOfflineBannerVisible)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: OfflineBanner(
                message: state.offlineMode
                    ? ContentLocalizer.tr(
                        'Offline mode active: showing cached announcements.',
                        language,
                      )
                    : ContentLocalizer.tr(
                        'No connection. Showing cached announcements.',
                        language,
                      ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _CategoryChip(
                    label: ContentLocalizer.tr('All', language),
                    active: category == 'All',
                    onTap: () => controller.setAnnouncementCategory('All'),
                  ),
                  const SizedBox(width: 8),
                  _CategoryChip(
                    label: ContentLocalizer.tr('Academic', language),
                    active: category == 'Academic',
                    onTap: () => controller.setAnnouncementCategory('Academic'),
                  ),
                  const SizedBox(width: 8),
                  _CategoryChip(
                    label: ContentLocalizer.tr('General', language),
                    active: category == 'General',
                    onTap: () => controller.setAnnouncementCategory('General'),
                  ),
                  const SizedBox(width: 8),
                  _CategoryChip(
                    label: ContentLocalizer.tr('Pinned', language),
                    active: category == 'Pinned',
                    onTap: () => controller.setAnnouncementCategory('Pinned'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshCampusData,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                itemCount: announcements.length,
                itemBuilder: (context, index) {
                  final item = announcements[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EDF4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.isPinned)
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFCB63),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                ContentLocalizer.tr('Pinned', language),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ContentLocalizer.announcementTitle(
                                    item.title,
                                    language,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A2438),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    controller.toggleAnnouncementPinned(item.id),
                                icon: Icon(
                                  item.isPinned
                                      ? Icons.push_pin_rounded
                                      : Icons.push_pin_outlined,
                                  color: item.isPinned
                                      ? const Color(0xFFB48B1D)
                                      : const Color(0xFF6C7890),
                                ),
                                tooltip: item.isPinned
                                    ? 'Unpin announcement'
                                    : 'Pin announcement',
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ContentLocalizer.announcementBody(
                              item.body,
                              language,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF5E6C88),
                              fontSize: 13.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ContentLocalizer.relativeTime(item.createdAt, language),
                            style: const TextStyle(
                              color: Color(0xFF6C7890),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF223761) : const Color(0xFF182C54),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: const Color(0xFF314977)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
