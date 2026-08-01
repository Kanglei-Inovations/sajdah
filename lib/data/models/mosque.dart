import 'dart:math' as math;

class Mosque {
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final double? rating;
  final int? userRatingsTotal;

  Mosque({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.rating,
    this.userRatingsTotal,
  });

  factory Mosque.fromMap(
    Map<String, dynamic> map,
    double currentLat,
    double currentLng,
  ) {
    final location = map['geometry']?['location'] ?? {};
    final double lat = (location['lat'] as num?)?.toDouble() ?? 0.0;
    final double lng = (location['lng'] as num?)?.toDouble() ?? 0.0;

    return Mosque(
      placeId: map['place_id'] ?? '',
      name: map['name'] ?? 'Mosque / Masjid',
      address: map['vicinity'] ?? map['formatted_address'] ?? 'Nearby Location',
      latitude: lat,
      longitude: lng,
      distanceKm: calculateDistance(currentLat, currentLng, lat, lng),
      rating: (map['rating'] as num?)?.toDouble(),
      userRatingsTotal: map['user_ratings_total'] as int?,
    );
  }

  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    if (lat1 == 0.0 || lon1 == 0.0 || lat2 == 0.0 || lon2 == 0.0) return 0.5;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final dist = 6371.0 * c;
    return dist < 0.1 ? 0.2 : double.parse(dist.toStringAsFixed(1));
  }
}
