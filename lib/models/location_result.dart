class LocationResult {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final String country;

  LocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.city = '',
    this.state = '',
    this.country = '',
  });

  @override
  String toString() => '$address ($latitude, $longitude)';
}
