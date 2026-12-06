import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/fleet_model.dart';
import '../models/app_user.dart';
import 'demerit_service.dart';

class FleetService {
  static final FleetService _instance = FleetService._internal();
  factory FleetService() => _instance;
  FleetService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DemeritService _demeritService = DemeritService();

  CollectionReference<Map<String, dynamic>> get _vehiclesRef =>
      _firestore.collection('fleet_vehicles');

  CollectionReference<Map<String, dynamic>> get _tripsRef =>
      _firestore.collection('fleet_trips');

  CollectionReference<Map<String, dynamic>> get _maintenanceRef =>
      _firestore.collection('fleet_maintenance');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Real-time stream of all fleet vehicles
  Stream<List<FleetVehicle>> watchFleetVehicles() {
    return _vehiclesRef.snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        // Asynchronously seed initial demo vehicles if empty
        seedDemoFleetData();
        return [];
      }
      return snapshot.docs
          .map((doc) => FleetVehicle.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  /// Real-time stream of transporters/drivers in the system
  Stream<List<AppUser>> watchTransporters() {
    return _usersRef
        .where('role', isEqualTo: 'transporter')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AppUser.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  /// Single vehicle watcher
  Stream<FleetVehicle?> watchVehicleById(String vehicleId) {
    return _vehiclesRef.doc(vehicleId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return FleetVehicle.fromMap(doc.id, doc.data()!);
    });
  }

  /// Add a new vehicle
  Future<String> addVehicle(FleetVehicle vehicle) async {
    final docRef = await _vehiclesRef.add(vehicle.toMap());
    return docRef.id;
  }

  /// Update existing vehicle details
  Future<void> updateVehicle(FleetVehicle vehicle) async {
    await _vehiclesRef.doc(vehicle.id).update(vehicle.toMap());
  }

  /// Update vehicle operational status & GPS coordinates
  Future<void> updateVehicleStatus(
    String vehicleId,
    String newStatus, {
    double? lat,
    double? lng,
    int? fuelLevel,
    double? speed,
  }) async {
    final updates = <String, dynamic>{
      'status': newStatus,
      'lastUpdated': DateTime.now().toIso8601String(),
    };
    if (lat != null) updates['currentLatitude'] = lat;
    if (lng != null) updates['currentLongitude'] = lng;
    if (fuelLevel != null) updates['fuelLevelPercent'] = fuelLevel;
    if (speed != null) updates['speedKmH'] = speed;

    await _vehiclesRef.doc(vehicleId).update(updates);
  }

  /// Assign or reassign driver to a vehicle
  Future<void> assignDriver({
    required String vehicleId,
    required String driverUid,
    required String driverName,
    required String driverPhone,
  }) async {
    await _vehiclesRef.doc(vehicleId).update({
      'assignedDriverUid': driverUid,
      'assignedDriverName': driverName,
      'assignedDriverPhone': driverPhone,
      'lastUpdated': DateTime.now().toIso8601String(),
    });

    // Also update driver's user document with assigned vehicle info if applicable
    if (driverUid.isNotEmpty) {
      final vDoc = await _vehiclesRef.doc(vehicleId).get();
      if (vDoc.exists) {
        final plate = vDoc.data()?['plateNumber'] as String? ?? '';
        final model = vDoc.data()?['vehicleModel'] as String? ?? '';
        await _usersRef.doc(driverUid).update({
          'vehicleNumber': plate,
          'vehicleModel': model,
        }).catchError((e) => debugPrint('Error updating user vehicle info: $e'));
      }
    }
  }

  /// Assign order/trip to a vehicle
  Future<void> assignOrderToVehicle({
    required String vehicleId,
    required String orderId,
    required String origin,
    required String destination,
  }) async {
    final vDoc = await _vehiclesRef.doc(vehicleId).get();
    if (!vDoc.exists) return;
    final vehicle = FleetVehicle.fromMap(vDoc.id, vDoc.data()!);

    await _vehiclesRef.doc(vehicleId).update({
      'activeOrderId': orderId,
      'status': 'in_transit',
      'lastUpdated': DateTime.now().toIso8601String(),
    });

    final trip = FleetTrip(
      id: '',
      vehicleId: vehicleId,
      driverUid: vehicle.assignedDriverUid,
      driverName: vehicle.assignedDriverName,
      orderId: orderId,
      origin: origin,
      destination: destination,
      status: 'in_transit',
      startTime: DateTime.now(),
    );

    await _tripsRef.add(trip.toMap());
  }

  /// Record maintenance log for a vehicle
  Future<void> addMaintenanceLog(FleetMaintenanceLog log) async {
    await _maintenanceRef.add(log.toMap());
    await _vehiclesRef.doc(log.vehicleId).update({
      'status': 'maintenance',
      'lastMaintenanceDate': log.servicedAt.toIso8601String(),
      'lastUpdated': DateTime.now().toIso8601String(),
    });
  }

  /// Stream of maintenance logs for a vehicle (or all if vehicleId is null)
  Stream<List<FleetMaintenanceLog>> watchMaintenanceLogs([String? vehicleId]) {
    Query<Map<String, dynamic>> query = _maintenanceRef;
    if (vehicleId != null && vehicleId.isNotEmpty) {
      query = query.where('vehicleId', isEqualTo: vehicleId);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => FleetMaintenanceLog.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => b.servicedAt.compareTo(a.servicedAt));
    });
  }

  /// Issue driver late delivery / violation penalty via DemeritService
  Future<void> issueDriverPenalty({
    required String driverUid,
    required String driverName,
    required String reason,
    double salaryDeduction = 0.0,
    String issuedBy = 'ADMIN_FLEET_MONITOR',
  }) async {
    await _demeritService.issueDemeritPoints(
      userId: driverUid,
      points: 1,
      reason: salaryDeduction > 0
          ? '$reason (Salary Cut: PKR ${salaryDeduction.toStringAsFixed(0)})'
          : reason,
      issuedBy: issuedBy,
    );
  }

  /// Seeds initial demo fleet vehicles if collection is empty
  Future<void> seedDemoFleetData() async {
    try {
      final snapshot = await _vehiclesRef.limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      final initialVehicles = [
        FleetVehicle(
          id: 'v_isuzu_1',
          plateNumber: 'ISB-3421',
          vehicleModel: 'Isuzu 3-Ton Truck',
          vehicleType: 'Truck',
          capacityKg: 3500.0,
          status: 'in_transit',
          assignedDriverUid: 'driver_kamran',
          assignedDriverName: 'Kamran Khan',
          assignedDriverPhone: '+92 301 5554321',
          currentCity: 'Islamabad',
          currentLatitude: 33.6844,
          currentLongitude: 73.0479,
          speedKmH: 45.0,
          fuelLevelPercent: 78,
          activeOrderId: 'ORD-40291',
          lastMaintenanceDate: DateTime.now().subtract(const Duration(days: 12)),
          lastUpdated: DateTime.now(),
        ),
        FleetVehicle(
          id: 'v_master_2',
          plateNumber: 'LHR-8890',
          vehicleModel: 'Master 1-Ton Van',
          vehicleType: 'Van',
          capacityKg: 1200.0,
          status: 'available',
          assignedDriverUid: 'driver_tariq',
          assignedDriverName: 'Tariq Ahmed',
          assignedDriverPhone: '+92 321 4441122',
          currentCity: 'Lahore',
          currentLatitude: 31.5204,
          currentLongitude: 74.3587,
          speedKmH: 0.0,
          fuelLevelPercent: 92,
          lastMaintenanceDate: DateTime.now().subtract(const Duration(days: 5)),
          lastUpdated: DateTime.now(),
        ),
        FleetVehicle(
          id: 'v_porter_3',
          plateNumber: 'KHI-5541',
          vehicleModel: 'Hyundai Porter Pickup',
          vehicleType: 'Pickup',
          capacityKg: 1800.0,
          status: 'in_transit',
          assignedDriverUid: 'driver_ali',
          assignedDriverName: 'Ali Hassan',
          assignedDriverPhone: '+92 300 9988776',
          currentCity: 'Karachi',
          currentLatitude: 24.8607,
          currentLongitude: 67.0011,
          speedKmH: 58.0,
          fuelLevelPercent: 64,
          activeOrderId: 'ORD-30112',
          lastMaintenanceDate: DateTime.now().subtract(const Duration(days: 20)),
          lastUpdated: DateTime.now(),
        ),
        FleetVehicle(
          id: 'v_hino_4',
          plateNumber: 'RAW-1204',
          vehicleModel: 'Hino 5-Ton Heavy Cargo',
          vehicleType: 'Heavy Truck',
          capacityKg: 5000.0,
          status: 'maintenance',
          assignedDriverUid: '',
          assignedDriverName: 'Unassigned',
          assignedDriverPhone: '',
          currentCity: 'Rawalpindi',
          currentLatitude: 33.5989,
          currentLongitude: 73.0441,
          speedKmH: 0.0,
          fuelLevelPercent: 40,
          lastMaintenanceDate: DateTime.now(),
          lastUpdated: DateTime.now(),
        ),
      ];

      for (final v in initialVehicles) {
        await _vehiclesRef.doc(v.id).set(v.toMap());
      }
      debugPrint('Demo fleet vehicles seeded successfully.');
    } catch (e) {
      debugPrint('Error seeding fleet data: $e');
    }
  }
}
