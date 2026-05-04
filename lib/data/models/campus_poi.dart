import 'package:latlong2/latlong.dart';

class CampusPoi {
  CampusPoi({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
  });

  final String id;
  final String name;
  final String category;
  final LatLng position;
}

