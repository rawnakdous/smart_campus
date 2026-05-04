import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/app_scope.dart';
import '../../data/models/campus_poi.dart';

class CampusMapScreen extends StatefulWidget {
  const CampusMapScreen({super.key});

  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen> {
  final MapController _mapController = MapController();
  static const LatLng _fallbackPosition = LatLng(6.5244, 3.3792);

  String _category = 'All';
  String _query = '';
  bool _requestedLocation = false;
  LatLng? _lastCenteredPosition;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedLocation) {
      return;
    }
    AppScope.of(context).updateCurrentLocation();
    _requestedLocation = true;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;
    final userPos = state.currentLocation == null
        ? _fallbackPosition
        : LatLng(state.currentLocation!.latitude, state.currentLocation!.longitude);
    final allPois = _buildCampusPois(userPos);

    _maybeRecenterOnUser(userPos);

    final filtered = allPois.where((poi) {
      final categoryOk = _category == 'All' || poi.category == _category;
      final queryOk = _query.trim().isEmpty ||
          poi.name.toLowerCase().contains(_query.toLowerCase());
      return categoryOk && queryOk;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color(0xFF0C204E),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 17),
                      SizedBox(width: 10),
                      Text(
                        'Campus Map',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Search for location...',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.search_rounded),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _MapChip(
                        label: 'All',
                        active: _category == 'All',
                        onTap: () => setState(() => _category = 'All'),
                      ),
                      const SizedBox(width: 8),
                      _MapChip(
                        label: 'Buildings',
                        active: _category == 'Buildings',
                        onTap: () => setState(() => _category = 'Buildings'),
                      ),
                      const SizedBox(width: 8),
                      _MapChip(
                        label: 'Food',
                        active: _category == 'Food',
                        onTap: () => setState(() => _category = 'Food'),
                      ),
                      const SizedBox(width: 8),
                      _MapChip(
                        label: 'Services',
                        active: _category == 'Services',
                        onTap: () => setState(() => _category = 'Services'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: userPos,
                      initialZoom: 16,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'smart_campus',
                      ),
                      MarkerLayer(
                        markers: [
                          ...filtered.map(
                            (poi) => Marker(
                              point: poi.position,
                              width: 48,
                              height: 48,
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: Color(0xFF1458B0),
                                size: 40,
                              ),
                            ),
                          ),
                          Marker(
                            point: userPos,
                            width: 38,
                            height: 38,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF2AC56E).withOpacity(0.3),
                              ),
                              child: const Icon(
                                Icons.my_location_rounded,
                                color: Color(0xFF1A8D4D),
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 12,
                    bottom: 160,
                    child: Column(
                      children: [
                        _zoomButton(
                          icon: Icons.add,
                          onTap: () => _mapController.move(
                            _mapController.camera.center,
                            _mapController.camera.zoom + 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _zoomButton(
                          icon: Icons.remove,
                          onTap: () => _mapController.move(
                            _mapController.camera.center,
                            _mapController.camera.zoom - 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.place_rounded,
                                color: Color(0xFF2AA662),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'You are here',
                                style: TextStyle(
                                  color: Color(0xFF1A2438),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.locating
                                ? 'Locating...'
                                : state.currentLocation == null
                                ? 'Location unavailable. Showing demo campus map.'
                                : 'Live position: ${userPos.latitude.toStringAsFixed(5)}, ${userPos.longitude.toStringAsFixed(5)}',
                            style: const TextStyle(
                              color: Color(0xFF6D7892),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _mapController.move(
                                userPos,
                                _mapController.camera.zoom,
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF29B87A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                minimumSize: const Size(double.infinity, 40),
                              ),
                              icon: const Icon(Icons.navigation_rounded),
                              label: const Text('Go to My Position'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _zoomButton({required IconData icon, required VoidCallback onTap}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF45526D)),
        onPressed: onTap,
      ),
    );
  }

  List<CampusPoi> _buildCampusPois(LatLng base) {
    return [
      CampusPoi(
        id: 'eng',
        name: 'Engineering Building',
        category: 'Buildings',
        position: LatLng(base.latitude + 0.0010, base.longitude + 0.0009),
      ),
      CampusPoi(
        id: 'main',
        name: 'Main Gate',
        category: 'Services',
        position: LatLng(base.latitude - 0.0008, base.longitude - 0.0008),
      ),
      CampusPoi(
        id: 'caf',
        name: 'Green Cafeteria',
        category: 'Food',
        position: LatLng(base.latitude + 0.0006, base.longitude - 0.0010),
      ),
      CampusPoi(
        id: 'lib',
        name: 'Library',
        category: 'Buildings',
        position: LatLng(base.latitude - 0.0010, base.longitude + 0.0011),
      ),
      CampusPoi(
        id: 'health',
        name: 'Health Center',
        category: 'Services',
        position: LatLng(base.latitude + 0.0003, base.longitude + 0.0014),
      ),
    ];
  }

  void _maybeRecenterOnUser(LatLng userPos) {
    final last = _lastCenteredPosition;
    if (last != null &&
        (last.latitude - userPos.latitude).abs() < 0.00005 &&
        (last.longitude - userPos.longitude).abs() < 0.00005) {
      return;
    }
    _lastCenteredPosition = userPos;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _mapController.move(userPos, _mapController.camera.zoom);
    });
  }
}

class _MapChip extends StatelessWidget {
  const _MapChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: active ? const Color(0xFF2FB86F) : const Color(0xFF102A58),
          border: Border.all(
            color: active ? Colors.transparent : const Color(0xFF2B4370),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
