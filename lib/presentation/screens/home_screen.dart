import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_routes.dart';
import '../widgets/offline_banner.dart';
import '../widgets/quick_action_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _requested = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) {
      return;
    }
    final controller = AppScope.of(context);
    if (controller.value.announcements.isEmpty && !controller.value.busy) {
      controller.refreshCampusData(showLoader: true);
    }
    _requested = true;
  }

  void _openNotificationsPanel(BuildContext context) {
    final controller = AppScope.of(context);
    final announcements = controller.value.announcements.take(6).toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F9FD),
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Row(
                  children: [
                    Icon(Icons.notifications_active_outlined),
                    SizedBox(width: 8),
                    Text(
                      'Recent Notifications',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (announcements.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No notifications yet.',
                    style: TextStyle(color: Color(0xFF6E7A93)),
                  ),
                )
              else
                ...announcements.map(
                  (item) => ListTile(
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).pushNamed(AppRoutes.announcements);
                    },
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _openQuickMenu(BuildContext context) {
    final controller = AppScope.of(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F9FD),
      showDragHandle: true,
      builder: (sheetContext) {
        Widget menuItem({
          required IconData icon,
          required String title,
          required VoidCallback onTap,
        }) {
          return ListTile(
            leading: Icon(icon),
            title: Text(title),
            onTap: () {
              Navigator.of(sheetContext).pop();
              onTap();
            },
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              menuItem(
                icon: Icons.home_rounded,
                title: 'Home',
                onTap: () => controller.setTab(0),
              ),
              menuItem(
                icon: Icons.calendar_month_rounded,
                title: 'Schedule',
                onTap: () => controller.setTab(1),
              ),
              menuItem(
                icon: Icons.map_rounded,
                title: 'Campus Map',
                onTap: () => controller.setTab(2),
              ),
              menuItem(
                icon: Icons.event_note_rounded,
                title: 'Events',
                onTap: () => controller.setTab(3),
              ),
              menuItem(
                icon: Icons.settings_rounded,
                title: 'Settings',
                onTap: () => controller.setTab(4),
              ),
              menuItem(
                icon: Icons.refresh_rounded,
                title: 'Refresh Data',
                onTap: () => controller.refreshCampusData(showLoader: true),
              ),
              menuItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                onTap: () => controller.logout(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _runSearch(BuildContext context, String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type something to search.')),
      );
      return;
    }

    final controller = AppScope.of(context);
    final state = controller.value;
    final schedule = controller.todaySchedule;
    final results = <_SearchResult>[];

    for (final item in schedule) {
      if (item.course.toLowerCase().contains(query) ||
          item.room.toLowerCase().contains(query)) {
        results.add(
          _SearchResult(
            icon: Icons.calendar_month_rounded,
            title: item.course,
            subtitle: 'Schedule - ${item.room}',
            onTap: () => controller.setTab(1),
          ),
        );
      }
    }

    for (final item in state.announcements) {
      if (item.title.toLowerCase().contains(query) ||
          item.body.toLowerCase().contains(query)) {
        results.add(
          _SearchResult(
            icon: Icons.campaign_outlined,
            title: item.title,
            subtitle: 'Announcement',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.announcements),
          ),
        );
      }
    }

    for (final item in state.events) {
      if (item.title.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query)) {
        results.add(
          _SearchResult(
            icon: Icons.event_note_rounded,
            title: item.title,
            subtitle: 'Event - ${item.location}',
            onTap: () {
              controller.setTab(3);
              Navigator.of(context).pushNamed(
                AppRoutes.eventDetail,
                arguments: item.id,
              );
            },
          ),
        );
      }
    }

    if ('map campus location directions'.contains(query)) {
      results.add(
        _SearchResult(
          icon: Icons.map_rounded,
          title: 'Campus Map',
          subtitle: 'Open map screen',
          onTap: () => controller.setTab(2),
        ),
      );
    }

    if (results.isEmpty) {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'No results found for your search.',
              style: TextStyle(
                color: Color(0xFF5F6C86),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFF7F9FD),
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final result = results[index];
              return ListTile(
                leading: Icon(result.icon),
                title: Text(result.title),
                subtitle: Text(result.subtitle),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  result.onTap();
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;
    final schedule = controller.todaySchedule;
    final announcementCount = state.announcements.length;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF081A44), Color(0xFF0D2C64), Color(0xFF0C3A5A)],
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF071B47).withOpacity(0.84),
                  const Color(0xFF0B2D67).withOpacity(0.88),
                  const Color(0xFF0B2D67).withOpacity(0.90),
                ],
              ),
            ),
          ),
          SafeArea(
            child: state.busy && state.announcements.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : RefreshIndicator(
                    onRefresh: controller.refreshCampusData,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
                      children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${state.userName.split(' ').first}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 39,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Good Morning!',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _openNotificationsPanel(context),
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF2BD57E),
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton(
                            onPressed: () => _openQuickMenu(context),
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) => _runSearch(context, value),
                        decoration: InputDecoration(
                          hintText: 'Search anything...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: InkWell(
                            onTap: () => _runSearch(
                              context,
                              _searchController.text,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              margin: const EdgeInsets.all(7),
                              width: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF8F0),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: Color(0xFF3FA965),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (state.isOfflineBannerVisible)
                        OfflineBanner(
                          message: state.offlineMode
                              ? 'Offline mode is enabled. Viewing cached campus data.'
                              : 'No network connection. Showing last synced data.',
                        ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A1732),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            state.errorMessage!.replaceFirst('Exception: ', ''),
                            style: const TextStyle(
                              color: Color(0xFFF8D9E4),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 1.02,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        shrinkWrap: true,
                        primary: false,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          QuickActionCard(
                            title: 'Timetable',
                            subtitle: 'Today: ${schedule.length} Classes',
                            icon: Icons.calendar_month_rounded,
                            iconColor: const Color(0xFF2D77D2),
                            iconBackground: const Color(0xFFDCEAFF),
                            onTap: () => controller.setTab(1),
                          ),
                          QuickActionCard(
                            title: 'Announcements',
                            subtitle: '$announcementCount New',
                            icon: Icons.campaign_outlined,
                            iconColor: const Color(0xFFE3825A),
                            iconBackground: const Color(0xFFFDE5DE),
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.announcements),
                          ),
                          QuickActionCard(
                            title: 'Events',
                            subtitle: 'Tech Fest Today',
                            icon: Icons.event_available_rounded,
                            iconColor: const Color(0xFF8B5CE5),
                            iconBackground: const Color(0xFFF0E5FF),
                            onTap: () => controller.setTab(3),
                          ),
                          QuickActionCard(
                            title: 'Campus Map',
                            subtitle: 'Explore',
                            icon: Icons.map_outlined,
                            iconColor: const Color(0xFF2FA866),
                            iconBackground: const Color(0xFFDCF6E9),
                            onTap: () => controller.setTab(2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 58),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Today's Schedule",
                                  style: TextStyle(
                                    color: Color(0xFF1A2437),
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () => controller.setTab(1),
                                  child: const Text(
                                    'View All',
                                    style: TextStyle(
                                      color: Color(0xFF4D7FD1),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (schedule.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  'No classes scheduled for today.',
                                  style: TextStyle(
                                    color: Color(0xFF6A768F),
                                    fontSize: 15,
                                  ),
                                ),
                              )
                            else
                              ...schedule.take(2).map((item) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 7),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 100,
                                        child: Text(
                                          DateFormat('h:mm a').format(item.start),
                                          style: const TextStyle(
                                            color: Color(0xFF29334C),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 17,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 14,
                                        height: 14,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF2FC86C),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.course,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Color(0xFF1D2538),
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              item.room,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF707A90),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResult {
  _SearchResult({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}
