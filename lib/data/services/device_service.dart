import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class DeviceService {
  DeviceService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<Position?> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<String?> pickImage({required ImageSource source}) async {
    final image = await _picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (image == null) {
      return null;
    }

    final directory = await getApplicationDocumentsDirectory();
    final notesDirectory = Directory('${directory.path}/event_notes');
    if (!await notesDirectory.exists()) {
      await notesDirectory.create(recursive: true);
    }
    final extension = image.path.split('.').last;
    final savedPath =
        '${notesDirectory.path}/event_note_${DateTime.now().microsecondsSinceEpoch}.$extension';
    await File(image.path).copy(savedPath);
    return savedPath;
  }
}
