import 'package:latlong2/latlong.dart';

/// Older orders use (0, 0) to represent a missing delivery pin.
LatLng? deliveryPoint(double? latitude, double? longitude) {
  if (latitude == null ||
      longitude == null ||
      !latitude.isFinite ||
      !longitude.isFinite ||
      latitude.abs() > 90 ||
      longitude.abs() > 180 ||
      (latitude == 0 && longitude == 0)) {
    return null;
  }
  return LatLng(latitude, longitude);
}

/// Google Maps uses the driver's device location as the origin when available.
Uri? googleMapsDrivingDirections({
  required String address,
  required String city,
  double? latitude,
  double? longitude,
}) {
  final point = deliveryPoint(latitude, longitude);
  final destination = point == null
      ? (address.trim().isEmpty ? '' : formatDeliveryAddress(address, city))
      : '${point.latitude},${point.longitude}';
  if (destination.isEmpty) return null;
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': destination,
    'travelmode': 'driving',
    'dir_action': 'navigate',
  });
}

String formatDeliveryAddress(String address, String city) {
  final street = address.trim();
  final locality = city.trim();
  if (street.isEmpty) return locality;
  if (locality.isEmpty ||
      street.toLowerCase().contains(locality.toLowerCase())) {
    return street;
  }
  return '$street, $locality';
}
