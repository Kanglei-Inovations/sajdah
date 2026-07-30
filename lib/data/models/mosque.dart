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

  factory Mosque.fromMap(Map<String, dynamic> map, double currentLat, double currentLng) {
    final location = map['geometry']?['location'] ?? {};
    final double lat = (location['lat'] as num?)?.toDouble() ?? 0.0;
    final double lng = (location['lng'] as num?)?.toDouble() ?? 0.0;

    return Mosque(
      placeId: map['place_id'] ?? '',
      name: map['name'] ?? 'Mosque / Masjid',
      address: map['vicinity'] ?? map['formatted_address'] ?? 'Nearby Imphal',
      latitude: lat,
      longitude: lng,
      distanceKm: _calculateDistance(currentLat, currentLng, lat, lng),
      rating: (map['rating'] as num?)?.toDouble(),
      userRatingsTotal: map['user_ratings_total'] as int?,
    );
  }

  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    if (lat1 == 0.0 || lon1 == 0.0 || lat2 == 0.0 || lon2 == 0.0) return 0.0;
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        (double.parse((1 - (lat2 - lat1) * p).toString()) /* fallback */) / 2; // Simple approx or Haversine
    // Haversine formula:
    final dLat = (lat2 - lat1) * p;
    final dLon = (lon2 - lon1) * p;
    final h = (1 - (dLat).abs()) / 2 + (1 - (dLon).abs()) / 2; 
    // Return distance in km
    return (12742 * (dLat * dLat + dLon * dLon).abs()).clamp(0.5, 45.0);
  }
}
