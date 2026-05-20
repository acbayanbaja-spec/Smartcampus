import 'package:geolocator/geolocator.dart';

import '../core/constants/app_constants.dart';

class CampusGeoService {
  Future<bool> isWithinCampus({double radiusMeters = CampusGeo.radiusMeters}) async {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      final req = await Geolocator.requestPermission();
      if (req == LocationPermission.denied ||
          req == LocationPermission.deniedForever) {
        return false;
      }
    }
    final pos = await Geolocator.getCurrentPosition();
    final distance = Geolocator.distanceBetween(
      pos.latitude,
      pos.longitude,
      CampusGeo.latitude,
      CampusGeo.longitude,
    );
    return distance <= radiusMeters;
  }
}
