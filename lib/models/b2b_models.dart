import 'product.dart';

enum UserRole {
  shopkeeper,
  wholesaler,
  company,
  transporter,
  admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.shopkeeper:
        return 'Shopkeeper / Retailer';
      case UserRole.wholesaler:
        return 'Wholesaler';
      case UserRole.company:
        return 'Company / Manufacturer';
      case UserRole.transporter:
        return 'Transporter / Courier';
      case UserRole.admin:
        return 'StockLink Admin';
    }
  }

  String get shortTag {
    switch (this) {
      case UserRole.shopkeeper:
        return 'SHOPKEEPER';
      case UserRole.wholesaler:
        return 'WHOLESALER';
      case UserRole.company:
        return 'COMPANY';
      case UserRole.transporter:
        return 'TRANSPORTER';
      case UserRole.admin:
        return 'ADMIN';
    }
  }
}

class SupplierQuote {
  final String supplierName;
  final double price;
  final bool isBestPrice;
  final String estimatedDelivery;

  const SupplierQuote({
    required this.supplierName,
    required this.price,
    required this.isBestPrice,
    required this.estimatedDelivery,
  });
}

class OrderItem {
  final String orderId;
  final String productName;
  final int quantity;
  final double totalAmount;
  final String status;
  final String deliveryAddress;
  final String transporterName;

  const OrderItem({
    required this.orderId,
    required this.productName,
    required this.quantity,
    required this.totalAmount,
    required this.status,
    required this.deliveryAddress,
    required this.transporterName,
  });
}

class TransporterJob {
  final String jobId;
  final String pickupLocation;
  final String deliveryDestination;
  final String cargoDetails;
  final double payout;
  final String distance;

  const TransporterJob({
    required this.jobId,
    required this.pickupLocation,
    required this.deliveryDestination,
    required this.cargoDetails,
    required this.payout,
    required this.distance,
  });
}

// Order Return / Fraud Investigation Request Model
class OrderReturnRequest {
  final String requestId;
  final String orderId;
  final String productName;
  final String requesterRole;
  final String requesterName;
  final String targetSupplier;
  final String reason;
  final double amount;
  String status; // 'PENDING_INVESTIGATION', 'RETURN_APPROVED', 'REJECTED'
  final DateTime createdAt;

  OrderReturnRequest({
    required this.requestId,
    required this.orderId,
    required this.productName,
    required this.requesterRole,
    required this.requesterName,
    required this.targetSupplier,
    required this.reason,
    required this.amount,
    this.status = 'PENDING_INVESTIGATION',
    required this.createdAt,
  });
}

// Business Entity & Demerit Points Tracking Model
class BusinessEntity {
  final String id;
  final String name;
  final UserRole role;
  final String email;
  int monthlyDemeritPoints; // Resets monthly, 5 points = Banning Threshold
  int consecutiveRefusals; // 3 consecutive non-deliveries = Removal Threshold
  String status; // 'ACTIVE', 'WARNING', 'BANNED'

  BusinessEntity({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.monthlyDemeritPoints = 0,
    this.consecutiveRefusals = 0,
    this.status = 'ACTIVE',
  });

  bool get isBanEligible =>
      monthlyDemeritPoints >= 5 || consecutiveRefusals >= 3;
}

// B2B Electronics & Computer Accessories Data Repository
class MockData {
  /// Empty product list — real products are stored exclusively in Firestore.
  static const List<Product> sampleProducts = [];

  static const List<SupplierQuote> sampleQuotes = [
    SupplierQuote(
      supplierName: 'National Hardware Ltd',
      price: 320000.0,
      isBestPrice: true,
      estimatedDelivery: 'Same Day Delivery (3 Hours)',
    ),
    SupplierQuote(
      supplierName: 'Apex Wholesalers',
      price: 335000.0,
      isBestPrice: false,
      estimatedDelivery: 'Next Day Delivery',
    ),
    SupplierQuote(
      supplierName: 'Global Electronics Imports',
      price: 340000.0,
      isBestPrice: false,
      estimatedDelivery: '2 Days Delivery',
    ),
  ];

  static const List<TransporterJob> sampleJobs = [
    TransporterJob(
      jobId: 'JOB-8812',
      pickupLocation: 'National Hardware Warehouse, Sector I-9',
      deliveryDestination: 'Apex Storefront, Blue Area Islamabad',
      cargoDetails: '15x GPU Crates & SSD Cartons (75kg fragile electronics)',
      payout: 6500.0,
      distance: '10 km',
    ),
    TransporterJob(
      jobId: 'JOB-8815',
      pickupLocation: 'Global Electronics Depot, Hub Logistics Center',
      deliveryDestination: 'City Tech Plaza, Sector F-10 Commercial Area',
      cargoDetails: '10x 4K Monitors & Mechanical Keyboards (110kg)',
      payout: 4800.0,
      distance: '7.5 km',
    ),
  ];

  static List<OrderReturnRequest> sampleReturnRequests = [
    OrderReturnRequest(
      requestId: 'RET-1092',
      orderId: 'ORD-89A12',
      productName: 'NVidia GeForce RTX 4080 Super 16GB GPU',
      requesterRole: 'Shopkeeper',
      requesterName: 'Apex Store',
      targetSupplier: 'National Hardware Ltd',
      reason: 'Defective GPU Core & Fraudulent Serial Number',
      amount: 320000.0,
      status: 'PENDING_INVESTIGATION',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    OrderReturnRequest(
      requestId: 'RET-1095',
      orderId: 'ORD-77C40',
      productName: 'Samsung 990 PRO 2TB NVMe M.2 SSD',
      requesterRole: 'Wholesaler',
      requesterName: 'Apex Wholesalers',
      targetSupplier: 'Global Electronics Imports',
      reason: 'Fake Non-Genuine Drive Controller',
      amount: 260000.0,
      status: 'PENDING_INVESTIGATION',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
  ];

  static List<BusinessEntity> sampleEntities = [
    BusinessEntity(
      id: 'ENT-301',
      name: 'National Hardware Ltd',
      role: UserRole.company,
      email: 'support@nationalhardware.com',
      monthlyDemeritPoints: 4, // 1 point away from ban threshold!
      consecutiveRefusals: 0,
      status: 'WARNING',
    ),
    BusinessEntity(
      id: 'ENT-302',
      name: 'Global Electronics Imports',
      role: UserRole.wholesaler,
      email: 'claims@globalelectronics.com',
      monthlyDemeritPoints: 5, // Exceeds 5 Demerit Points threshold!
      consecutiveRefusals: 0,
      status: 'WARNING',
    ),
    BusinessEntity(
      id: 'ENT-303',
      name: 'Problematic Retail Store',
      role: UserRole.shopkeeper,
      email: 'orders@problemstore.com',
      monthlyDemeritPoints: 1,
      consecutiveRefusals: 3, // 3 consecutive non-deliveries!
      status: 'WARNING',
    ),
    BusinessEntity(
      id: 'ENT-304',
      name: 'Apex Store',
      role: UserRole.shopkeeper,
      email: 'contact@apexstore.com',
      monthlyDemeritPoints: 0,
      consecutiveRefusals: 0,
      status: 'ACTIVE',
    ),
  ];
}
