import 'dart:math' as math;

import 'hotel.dart';

/// Great-circle distance in metres between two points.
///
/// Written out rather than taken from geolocator so it can be unit tested
/// without a device.
double distanceMetres(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  const double earthRadius = 6371000;
  final double dLat = _radians(lat2 - lat1);
  final double dLon = _radians(lon2 - lon1);
  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radians(lat1)) *
          math.cos(_radians(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _radians(double degrees) => degrees * math.pi / 180;

/// The hotel closest to a point, or null when the list is empty.
Hotel? nearestHotel(List<Hotel> hotels, double lat, double lon) {
  if (hotels.isEmpty) return null;
  Hotel best = hotels.first;
  double bestDistance = distanceMetres(lat, lon, best.latitude, best.longitude);
  for (final Hotel hotel in hotels.skip(1)) {
    final double d =
        distanceMetres(lat, lon, hotel.latitude, hotel.longitude);
    if (d < bestDistance) {
      best = hotel;
      bestDistance = d;
    }
  }
  return best;
}

/// "1.2 km away" or "840 m away", for the nearest hotel message.
String describeDistance(double metres) {
  if (metres < 1000) return '${metres.round()} m away';
  return '${(metres / 1000).toStringAsFixed(1)} km away';
}
