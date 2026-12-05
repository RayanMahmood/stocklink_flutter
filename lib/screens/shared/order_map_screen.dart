import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import 'location_picker_screen.dart';

class OrderMapScreen extends StatefulWidget {
  final UserRole viewerRole;
  final VoidCallback? onBack;
  final dynamic order;

  const OrderMapScreen({
    super.key,
    this.viewerRole = UserRole.shopkeeper,
    this.onBack,
    this.order,
  });

  @override
  State<OrderMapScreen> createState() => _OrderMapScreenState();
}

class _OrderMapScreenState extends State<OrderMapScreen> {
  final MapController _mapController = MapController();

  // Real GPS Coordinates (Islamabad B2B Logistics Route Example)
  static const LatLng _pickupLatLng = LatLng(33.6600, 73.0500); // Warehouse, Sector I-9
  static const LatLng _driverLatLng = LatLng(33.6750, 73.0600); // Live Driver Truck
  LatLng _deliveryLatLng = const LatLng(33.6844, 73.0479); // Apex Store, Sector F-10

  MapTileType _currentMapType = MapTileType.standard;
  bool _disputeSubmitted = false;
  double _userRating = 5.0;
  bool _hasRatedDriver = false;
  bool _orderDelivered = false;
  bool _absentReceiverReported = false;
  String _deliveryAddressLabel = 'Apex Tech Plaza, Sector F-10 Commercial Area, Islamabad';

  @override
  void dispose() {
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

  void _showDriverRatingModal() {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Rate Transporter Driver',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppTheme.blue,
                    child: Icon(Icons.person_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kamran Khan',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy),
                  ),
                  const Text(
                    'Isuzu 3-Ton Truck • ABC-1234',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        icon: Icon(
                          starValue <= _userRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 32,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            _userRating = starValue.toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    maxLines: 2,
                    decoration: AppTheme.inputDecoration(
                        hintText: 'Share review comment for driver service...'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    minimumSize: const Size(130, 40),
                  ),
                  onPressed: () {
                    setState(() {
                      _hasRatedDriver = true;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Thank you! Submitted ${_userRating.toStringAsFixed(0)}-Star Rating for driver Kamran Khan.'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                  child: const Text('Submit Rating',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showReturnDisputeModal() {
    final reasonController = TextEditingController();
    String selectedReason = 'Defective / Faulty Hardware';
    final reasons = [
      'Defective / Faulty Hardware',
      'Fake / Fraudulent Product',
      'Damaged Electronics Cargo',
      'Refused Delivery / Non-Acceptance',
      'Other Dispute'
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.report_problem_rounded,
                      color: AppTheme.error, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Report Order Dispute / Return',
                    style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Reason for Dispute:',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedReason,
                    decoration: AppTheme.inputDecoration(hintText: 'Select reason'),
                    items: reasons
                        .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r,
                                  style: const TextStyle(fontSize: 12.5)),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedReason = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    decoration: AppTheme.inputDecoration(
                        hintText:
                            'Provide detailed evidence notes for StockLink Admin review...'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.error,
                    minimumSize: const Size(130, 40),
                  ),
                  onPressed: () async {
                    setState(() {
                      _disputeSubmitted = true;
                    });

                    try {
                      final authUser = FirebaseAuth.instance.currentUser;
                      if (authUser != null) {
                        await FirebaseFirestore.instance.collection('disputes').add({
                          'requestId': 'RET-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
                          'orderId': widget.order?.id ?? 'ORD-89A12',
                          'productName': 'Electronics / Hardware Cargo',
                          'requesterRole': widget.viewerRole.shortTag,
                          'requesterName': authUser.displayName ?? 'User',
                          'targetSupplier': 'National Hardware Ltd',
                          'reason': '$selectedReason: ${reasonController.text.trim()}',
                          'amount': 45000.0,
                          'status': 'PENDING_INVESTIGATION',
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                      }
                    } catch (e) {
                      debugPrint('Error saving dispute: $e');
                    }

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Dispute submitted to StockLink Admin! Escalated for investigation.'),
                        backgroundColor: AppTheme.error,
                      ),
                    );
                  },
                  child: const Text('Submit Case',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAbsentReceiverModal() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.person_off_rounded, color: AppTheme.error, size: 28),
              SizedBox(width: 8),
              Text(
                'Report Absent Receiver',
                style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy),
              ),
            ],
          ),
          content: const Text(
            'Confirm that the shopkeeper/receiver is absent or unreachable at the destination delivery address. StockLink Admin will freeze order payout and assist.',
            style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                minimumSize: const Size(140, 40),
              ),
              onPressed: () {
                setState(() {
                  _absentReceiverReported = true;
                });
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Reported Absent Receiver! StockLink Admin will investigate and contact receiver.'),
                    backgroundColor: AppTheme.error,
                  ),
                );
              },
              child: const Text('Report to Admin',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openLocationPicker() async {
    final result = await Navigator.push<LocationResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLatitude: _deliveryLatLng.latitude,
          initialLongitude: _deliveryLatLng.longitude,
          initialAddress: _deliveryAddressLabel,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _deliveryLatLng = LatLng(result.latitude, result.longitude);
        _deliveryAddressLabel = result.address;
      });

      _mapController.move(_deliveryLatLng, 15.0);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated delivery spot on Map: ${result.address}'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.viewerRole == UserRole.transporter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Delivery Map #ORD-89A12'),
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_location_alt_rounded),
            tooltip: 'Pick Delivery Spot on Map',
            onPressed: _openLocationPicker,
          ),
          PopupMenuButton<MapTileType>(
            icon: const Icon(Icons.layers_rounded),
            tooltip: 'Map View Type',
            onSelected: (type) => setState(() => _currentMapType = type),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: MapTileType.standard,
                child: Text('OpenStreetMap'),
              ),
              const PopupMenuItem(
                value: MapTileType.satellite,
                child: Text('Satellite View'),
              ),
              const PopupMenuItem(
                value: MapTileType.topo,
                child: Text('Terrain View'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.blue,
                minimumSize: const Size(85, 36),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () {
                final phone = isDriver ? '+92 301 5554321' : '+92 333 7778899';
                final person =
                    isDriver ? 'Customer Tariq Mehmood' : 'Driver Kamran Khan';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling $person: $phone')),
                );
              },
              icon: const Icon(Icons.phone_rounded, size: 15),
              label: Text(isDriver ? 'Call Receiver' : 'Call Driver',
                  style: const TextStyle(fontSize: 11.5)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // OpenStreetMap View Component
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _driverLatLng,
                      initialZoom: 13.5,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: _tileUrl,
                        userAgentPackageName: 'com.example.stocklink',
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [_pickupLatLng, _driverLatLng, _deliveryLatLng],
                            color: AppTheme.blue,
                            strokeWidth: 5.0,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pickupLatLng,
                            width: 40,
                            height: 40,
                            child: const Tooltip(
                              message: 'Warehouse Pickup: Sector I-9 Logistics Hub',
                              child: Icon(Icons.store_rounded, color: Colors.orange, size: 36),
                            ),
                          ),
                          Marker(
                            point: _driverLatLng,
                            width: 40,
                            height: 40,
                            child: const Tooltip(
                              message: 'Driver Kamran Khan (ABC-1234)',
                              child: Icon(Icons.local_shipping_rounded, color: AppTheme.blue, size: 36),
                            ),
                          ),
                          Marker(
                            point: _deliveryLatLng,
                            width: 40,
                            height: 40,
                            child: Tooltip(
                              message: 'Delivery Spot: $_deliveryAddressLabel',
                              child: const Icon(Icons.location_on_rounded, color: Colors.redAccent, size: 38),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Map Floating Banner: Selected Location Action
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.navy,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.navigation_rounded,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Live Navigation (OpenStreetMap)',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                                Text(
                                  'Destination: $_deliveryAddressLabel',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 10.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: _openLocationPicker,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.blue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Select Location',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Order Status & Info Card
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.cardDecoration(borderRadius: 22),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor:
                                isDriver ? AppTheme.purple : AppTheme.blue,
                            child: Icon(
                                isDriver
                                    ? Icons.store_rounded
                                    : Icons.person_rounded,
                                color: Colors.white,
                                size: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isDriver
                                      ? 'Receiver: Apex Store (Tariq Mehmood)'
                                      : 'Driver: Kamran Khan (⭐ 4.9)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: AppTheme.navy),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isDriver
                                      ? 'Contact Phone: +92 301 5554321'
                                      : 'Isuzu 3-Ton Truck • ABC-1234',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'ORDER ID: #ORD-89A12',
                            style: TextStyle(
                              color: AppTheme.purple,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _orderDelivered
                                ? const Color(0xFFECFDF5)
                                : (_absentReceiverReported
                                    ? const Color(0xFFFEE2E2)
                                    : (_disputeSubmitted
                                        ? const Color(0xFFFEF3C7)
                                        : const Color(0xFFEFF6FF))),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _orderDelivered
                                ? 'DELIVERED AT DESTINATION'
                                : (_absentReceiverReported
                                    ? 'RECEIVER ABSENT (REPORTED)'
                                    : (_disputeSubmitted
                                        ? 'UNDER ADMIN INVESTIGATION'
                                        : 'DISPATCHED')),
                            style: TextStyle(
                              color: _orderDelivered
                                  ? AppTheme.success
                                  : (_absentReceiverReported
                                      ? AppTheme.error
                                      : (_disputeSubmitted
                                          ? AppTheme.warning
                                          : AppTheme.blue)),
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '📍 $_deliveryAddressLabel',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navy,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Action Buttons
                    if (isDriver) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _orderDelivered
                                    ? AppTheme.success
                                    : AppTheme.blue,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: () {
                                setState(() {
                                  _orderDelivered = true;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Marked Order #ORD-89A12 as Delivered!'),
                                      backgroundColor: AppTheme.success),
                                );
                              },
                              icon: Icon(
                                  _orderDelivered
                                      ? Icons.check_circle_rounded
                                      : Icons.local_shipping_rounded,
                                  size: 16),
                              label: Text(
                                  _orderDelivered
                                      ? 'Delivered ✓'
                                      : 'Mark Delivered',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                side: const BorderSide(color: AppTheme.error),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showAbsentReceiverModal,
                              icon: const Icon(Icons.person_off_rounded,
                                  size: 16),
                              label: const Text('Report Absent Receiver',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _hasRatedDriver
                                    ? AppTheme.success
                                    : const Color(0xFFF59E0B),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showDriverRatingModal,
                              icon: Icon(
                                  _hasRatedDriver
                                      ? Icons.check_circle_rounded
                                      : Icons.star_rounded,
                                  size: 16),
                              label: Text(
                                _hasRatedDriver
                                    ? 'Rated (${_userRating.toStringAsFixed(0)}★)'
                                    : 'Rate Driver',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                side: const BorderSide(color: AppTheme.error),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showReturnDisputeModal,
                              icon: const Icon(Icons.report_problem_rounded,
                                  size: 16),
                              label: const Text('Report Fraud',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
