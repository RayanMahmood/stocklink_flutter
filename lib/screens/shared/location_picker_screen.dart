import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import '../../theme/app_theme.dart';
import '../../models/location_result.dart';

enum MapTileType { standard, satellite, topo }

class LocationPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const LocationPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  
  // Default fallback center: Islamabad, Pakistan
  static const double _defaultLat = 33.6844;
  static const double _defaultLng = 73.0479;

  late double _selectedLat;
  late double _selectedLng;
  String _selectedAddress = 'Fetching location...';
  String _selectedCity = 'Islamabad';
  String _selectedCountry = 'Pakistan';

  bool _isLoadingAddress = false;
  bool _isGettingLocation = false;
  MapTileType _currentMapType = MapTileType.standard;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedLat = widget.initialLatitude ?? _defaultLat;
    _selectedLng = widget.initialLongitude ?? _defaultLng;
    if (widget.initialAddress != null && widget.initialAddress!.isNotEmpty) {
      _selectedAddress = widget.initialAddress!;
    } else {
      _reverseGeocode(_selectedLat, _selectedLng);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String get _tileUrl {
    switch (_currentMapType) {
      case MapTileType.satellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case MapTileType.topo:
        return 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
      case MapTileType.standard:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    setState(() {
      _isLoadingAddress = true;
      _selectedLat = lat;
      _selectedLng = lng;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final street = place.street ?? place.subLocality ?? '';
        final locality = place.locality ?? place.subAdministrativeArea ?? '';
        final country = place.country ?? '';
        
        final formattedAddress = [
          if (street.isNotEmpty) street,
          if (locality.isNotEmpty) locality,
          if (country.isNotEmpty) country
        ].join(', ');

        if (mounted) {
          setState(() {
            _selectedAddress = formattedAddress.isNotEmpty
                ? formattedAddress
                : 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
            _selectedCity = locality.isNotEmpty ? locality : 'Islamabad';
            _selectedCountry = country.isNotEmpty ? country : 'Pakistan';
            _isLoadingAddress = false;
          });
        }
        return;
      }
    } catch (_) {}

    // Fallback: OpenStreetMap Nominatim
    try {
      final response = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng'),
        headers: {'User-Agent': 'StockLink_Flutter_App'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final displayName = data['display_name'] as String?;
        final addressObj = data['address'] as Map<String, dynamic>?;
        final city = addressObj?['city'] ?? addressObj?['town'] ?? addressObj?['state'] ?? 'Islamabad';
        final country = addressObj?['country'] ?? 'Pakistan';

        if (displayName != null && mounted) {
          setState(() {
            _selectedAddress = displayName;
            _selectedCity = city;
            _selectedCountry = country;
            _isLoadingAddress = false;
          });
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _selectedAddress =
            'Location Pin (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
        _isLoadingAddress = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location services are disabled on your device.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location permission denied.'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Location permissions are permanently denied in settings.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final newLatLng = LatLng(position.latitude, position.longitude);
      _mapController.move(newLatLng, 16.0);
      await _reverseGeocode(position.latitude, position.longitude);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get GPS location: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _searchAndNavigate() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoadingAddress = true);

    try {
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final target = LatLng(loc.latitude, loc.longitude);
        _mapController.move(target, 15.0);
        await _reverseGeocode(loc.latitude, loc.longitude);
        return;
      }
    } catch (_) {}

    try {
      final response = await http.get(
        Uri.parse('https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}'),
        headers: {'User-Agent': 'StockLink_Flutter_App'},
      );

      if (response.statusCode == 200) {
        final List results = jsonDecode(response.body);
        if (results.isNotEmpty) {
          final first = results.first;
          final lat = double.parse(first['lat']);
          final lon = double.parse(first['lon']);
          final target = LatLng(lat, lon);
          _mapController.move(target, 15.0);
          await _reverseGeocode(lat, lon);
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No location found for "$query"')),
      );
    }

    if (mounted) setState(() => _isLoadingAddress = false);
  }

  void _confirmSelection() {
    final result = LocationResult(
      latitude: _selectedLat,
      longitude: _selectedLng,
      address: _selectedAddress,
      city: _selectedCity,
      country: _selectedCountry,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Location on Map',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<MapTileType>(
            icon: const Icon(Icons.layers_rounded, color: Colors.white),
            tooltip: 'Map Layer Type',
            onSelected: (MapTileType type) {
              setState(() => _currentMapType = type);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: MapTileType.standard,
                child: Row(
                  children: [
                    Icon(Icons.map_outlined, color: AppTheme.blue),
                    SizedBox(width: 8),
                    Text('OpenStreetMap'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: MapTileType.satellite,
                child: Row(
                  children: [
                    Icon(Icons.satellite_alt_rounded, color: AppTheme.blue),
                    SizedBox(width: 8),
                    Text('Satellite View'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: MapTileType.topo,
                child: Row(
                  children: [
                    Icon(Icons.terrain_rounded, color: AppTheme.blue),
                    SizedBox(width: 8),
                    Text('Terrain View'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. OpenStreetMap FlutterMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(_selectedLat, _selectedLng),
              initialZoom: 15.0,
              onTap: (tapPosition, point) {
                _mapController.move(point, _mapController.camera.zoom);
                _reverseGeocode(point.latitude, point.longitude);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrl,
                userAgentPackageName: 'com.example.stocklink',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(_selectedLat, _selectedLng),
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.redAccent,
                      size: 46,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. Center Pin Hint Banner
          Positioned(
            top: 76,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.navy.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 6),
                  ],
                ),
                child: const Text(
                  '📍 Tap anywhere on map to set location pin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // 3. Top Search Box Bar
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppTheme.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search city, street or address...',
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                        ),
                        onSubmitted: (_) => _searchAndNavigate(),
                      ),
                    ),
                    if (_isLoadingAddress)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded,
                            color: AppTheme.navy),
                        onPressed: _searchAndNavigate,
                      ),
                  ],
                ),
              ),
            ),
          ),

          // 4. GPS Current Location FAB
          Positioned(
            right: 16,
            bottom: 210,
            child: FloatingActionButton.small(
              heroTag: 'gps_fab',
              backgroundColor: AppTheme.navy,
              foregroundColor: Colors.white,
              onPressed: _isGettingLocation ? null : _getCurrentLocation,
              child: _isGettingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.my_location_rounded),
            ),
          ),

          // 5. Bottom Location Detail Card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on_rounded,
                          color: AppTheme.blue, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Selected Location Detail',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    _selectedAddress,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navy,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.location_city_rounded,
                            size: 14, color: AppTheme.blue),
                        label: Text(
                          _selectedCity.isNotEmpty
                              ? _selectedCity
                              : 'Islamabad',
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: AppTheme.surface,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Lat: ${_selectedLat.toStringAsFixed(5)}, Lng: ${_selectedLng.toStringAsFixed(5)}',
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _confirmSelection,
                      icon: const Icon(Icons.check_circle_rounded),
                      label: const Text(
                        'Confirm Selected Location',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800),
                      ),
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
