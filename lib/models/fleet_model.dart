class FleetVehicle {
  final String id;
  final String plateNumber;
  final String vehicleModel;
  final String vehicleType; // e.g. 'Truck', 'Van', 'Pickup', 'Motorcycle'
  final double capacityKg;
  final String status; // 'available', 'in_transit', 'maintenance', 'idle'
  final String assignedDriverUid;
  final String assignedDriverName;
  final String assignedDriverPhone;
  final String currentCity;
  final double currentLatitude;
  final double currentLongitude;
  final double speedKmH;
  final int fuelLevelPercent;
  final String activeOrderId;
  final DateTime? lastMaintenanceDate;
  final DateTime lastUpdated;

  const FleetVehicle({
    required this.id,
    required this.plateNumber,
    required this.vehicleModel,
    this.vehicleType = 'Truck',
    this.capacityKg = 3000.0,
    this.status = 'available',
    this.assignedDriverUid = '',
    this.assignedDriverName = '',
    this.assignedDriverPhone = '',
    this.currentCity = 'Islamabad',
    this.currentLatitude = 33.6844,
    this.currentLongitude = 73.0479,
    this.speedKmH = 0.0,
    this.fuelLevelPercent = 85,
    this.activeOrderId = '',
    this.lastMaintenanceDate,
    required this.lastUpdated,
  });

  bool get isAvailable => status.toLowerCase() == 'available';
  bool get isInTransit => status.toLowerCase() == 'in_transit';
  bool get isMaintenance => status.toLowerCase() == 'maintenance';
  bool get isIdle => status.toLowerCase() == 'idle';

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'in_transit':
        return 'In Transit';
      case 'maintenance':
        return 'Maintenance';
      case 'idle':
        return 'Idle';
      case 'available':
      default:
        return 'Available';
    }
  }

  factory FleetVehicle.fromMap(String id, Map<String, dynamic> map) {
    return FleetVehicle(
      id: id,
      plateNumber: map['plateNumber'] as String? ?? '',
      vehicleModel: map['vehicleModel'] as String? ?? '',
      vehicleType: map['vehicleType'] as String? ?? 'Truck',
      capacityKg: (map['capacityKg'] as num? ?? 3000.0).toDouble(),
      status: map['status'] as String? ?? 'available',
      assignedDriverUid: map['assignedDriverUid'] as String? ?? '',
      assignedDriverName: map['assignedDriverName'] as String? ?? '',
      assignedDriverPhone: map['assignedDriverPhone'] as String? ?? '',
      currentCity: map['currentCity'] as String? ?? 'Islamabad',
      currentLatitude: (map['currentLatitude'] as num? ?? 33.6844).toDouble(),
      currentLongitude: (map['currentLongitude'] as num? ?? 73.0479).toDouble(),
      speedKmH: (map['speedKmH'] as num? ?? 0.0).toDouble(),
      fuelLevelPercent: (map['fuelLevelPercent'] as num? ?? 85).toInt(),
      activeOrderId: map['activeOrderId'] as String? ?? '',
      lastMaintenanceDate: map['lastMaintenanceDate'] != null
          ? DateTime.tryParse(map['lastMaintenanceDate'].toString())
          : null,
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.tryParse(map['lastUpdated'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plateNumber': plateNumber,
      'vehicleModel': vehicleModel,
      'vehicleType': vehicleType,
      'capacityKg': capacityKg,
      'status': status,
      'assignedDriverUid': assignedDriverUid,
      'assignedDriverName': assignedDriverName,
      'assignedDriverPhone': assignedDriverPhone,
      'currentCity': currentCity,
      'currentLatitude': currentLatitude,
      'currentLongitude': currentLongitude,
      'speedKmH': speedKmH,
      'fuelLevelPercent': fuelLevelPercent,
      'activeOrderId': activeOrderId,
      'lastMaintenanceDate': lastMaintenanceDate?.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  FleetVehicle copyWith({
    String? plateNumber,
    String? vehicleModel,
    String? vehicleType,
    double? capacityKg,
    String? status,
    String? assignedDriverUid,
    String? assignedDriverName,
    String? assignedDriverPhone,
    String? currentCity,
    double? currentLatitude,
    double? currentLongitude,
    double? speedKmH,
    int? fuelLevelPercent,
    String? activeOrderId,
    DateTime? lastMaintenanceDate,
    DateTime? lastUpdated,
  }) {
    return FleetVehicle(
      id: id,
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleType: vehicleType ?? this.vehicleType,
      capacityKg: capacityKg ?? this.capacityKg,
      status: status ?? this.status,
      assignedDriverUid: assignedDriverUid ?? this.assignedDriverUid,
      assignedDriverName: assignedDriverName ?? this.assignedDriverName,
      assignedDriverPhone: assignedDriverPhone ?? this.assignedDriverPhone,
      currentCity: currentCity ?? this.currentCity,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      speedKmH: speedKmH ?? this.speedKmH,
      fuelLevelPercent: fuelLevelPercent ?? this.fuelLevelPercent,
      activeOrderId: activeOrderId ?? this.activeOrderId,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }
}

class FleetTrip {
  final String id;
  final String vehicleId;
  final String driverUid;
  final String driverName;
  final String orderId;
  final String origin;
  final String destination;
  final String status; // 'assigned', 'in_transit', 'delivered', 'delayed'
  final DateTime startTime;
  final DateTime? endTime;
  final double distanceKm;
  final String notes;

  const FleetTrip({
    required this.id,
    required this.vehicleId,
    required this.driverUid,
    required this.driverName,
    required this.orderId,
    required this.origin,
    required this.destination,
    this.status = 'assigned',
    required this.startTime,
    this.endTime,
    this.distanceKm = 0.0,
    this.notes = '',
  });

  factory FleetTrip.fromMap(String id, Map<String, dynamic> map) {
    return FleetTrip(
      id: id,
      vehicleId: map['vehicleId'] as String? ?? '',
      driverUid: map['driverUid'] as String? ?? '',
      driverName: map['driverName'] as String? ?? '',
      orderId: map['orderId'] as String? ?? '',
      origin: map['origin'] as String? ?? '',
      destination: map['destination'] as String? ?? '',
      status: map['status'] as String? ?? 'assigned',
      startTime: map['startTime'] != null
          ? DateTime.tryParse(map['startTime'].toString()) ?? DateTime.now()
          : DateTime.now(),
      endTime: map['endTime'] != null
          ? DateTime.tryParse(map['endTime'].toString())
          : null,
      distanceKm: (map['distanceKm'] as num? ?? 0.0).toDouble(),
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'driverUid': driverUid,
      'driverName': driverName,
      'orderId': orderId,
      'origin': origin,
      'destination': destination,
      'status': status,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'distanceKm': distanceKm,
      'notes': notes,
    };
  }
}

class FleetMaintenanceLog {
  final String id;
  final String vehicleId;
  final String vehiclePlate;
  final String serviceType; // Oil Change, Tire Replacement, Engine Service, Brake Inspection
  final double cost;
  final DateTime servicedAt;
  final String notes;
  final String performedBy;

  const FleetMaintenanceLog({
    required this.id,
    required this.vehicleId,
    required this.vehiclePlate,
    required this.serviceType,
    required this.cost,
    required this.servicedAt,
    this.notes = '',
    this.performedBy = 'StockLink Fleet Workshop',
  });

  factory FleetMaintenanceLog.fromMap(String id, Map<String, dynamic> map) {
    return FleetMaintenanceLog(
      id: id,
      vehicleId: map['vehicleId'] as String? ?? '',
      vehiclePlate: map['vehiclePlate'] as String? ?? '',
      serviceType: map['serviceType'] as String? ?? 'General Inspection',
      cost: (map['cost'] as num? ?? 0.0).toDouble(),
      servicedAt: map['servicedAt'] != null
          ? DateTime.tryParse(map['servicedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      notes: map['notes'] as String? ?? '',
      performedBy: map['performedBy'] as String? ?? 'StockLink Fleet Workshop',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'vehiclePlate': vehiclePlate,
      'serviceType': serviceType,
      'cost': cost,
      'servicedAt': servicedAt.toIso8601String(),
      'notes': notes,
      'performedBy': performedBy,
    };
  }
}
