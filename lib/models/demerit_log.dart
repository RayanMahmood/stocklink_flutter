import 'package:cloud_firestore/cloud_firestore.dart';

/// Demerit Penalty Violation Types
enum DemeritViolationType {
  disputeApproved,
  lateDelivery,
  counterfeitProduct,
  orderCancellation,
  consecutiveRefusal,
  manualAdjustment,
  deduction,
  reset,
}

extension DemeritViolationTypeExtension on DemeritViolationType {
  String get code {
    switch (this) {
      case DemeritViolationType.disputeApproved:
        return 'DISPUTE_APPROVED';
      case DemeritViolationType.lateDelivery:
        return 'LATE_DELIVERY';
      case DemeritViolationType.counterfeitProduct:
        return 'COUNTERFEIT_PRODUCT';
      case DemeritViolationType.orderCancellation:
        return 'ORDER_CANCELLATION';
      case DemeritViolationType.consecutiveRefusal:
        return 'CONSECUTIVE_REFUSAL';
      case DemeritViolationType.manualAdjustment:
        return 'MANUAL_ADJUSTMENT';
      case DemeritViolationType.deduction:
        return 'DEDUCTION';
      case DemeritViolationType.reset:
        return 'RESET';
    }
  }

  static DemeritViolationType fromCode(String code) {
    switch (code.toUpperCase()) {
      case 'DISPUTE_APPROVED':
        return DemeritViolationType.disputeApproved;
      case 'LATE_DELIVERY':
        return DemeritViolationType.lateDelivery;
      case 'COUNTERFEIT_PRODUCT':
        return DemeritViolationType.counterfeitProduct;
      case 'ORDER_CANCELLATION':
        return DemeritViolationType.orderCancellation;
      case 'CONSECUTIVE_REFUSAL':
        return DemeritViolationType.consecutiveRefusal;
      case 'DEDUCTION':
        return DemeritViolationType.deduction;
      case 'RESET':
        return DemeritViolationType.reset;
      case 'MANUAL_ADJUSTMENT':
      default:
        return DemeritViolationType.manualAdjustment;
    }
  }
}

/// Audit log entry representing an issued or deducted demerit penalty
class DemeritLog {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final int pointsDelta;
  final int previousPoints;
  final int newPoints;
  final String reason;
  final DemeritViolationType violationType;
  final String orderId;
  final String issuedBy;
  final DateTime createdAt;

  const DemeritLog({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.pointsDelta,
    required this.previousPoints,
    required this.newPoints,
    required this.reason,
    required this.violationType,
    this.orderId = '',
    this.issuedBy = 'ADMIN',
    required this.createdAt,
  });

  factory DemeritLog.fromMap(String id, Map<String, dynamic> map) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return DemeritLog(
      id: id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'User',
      userRole: map['userRole'] as String? ?? '',
      pointsDelta: (map['pointsDelta'] as num? ?? 1).toInt(),
      previousPoints: (map['previousPoints'] as num? ?? 0).toInt(),
      newPoints: (map['newPoints'] as num? ?? 0).toInt(),
      reason: map['reason'] as String? ?? '',
      violationType: DemeritViolationTypeExtension.fromCode(
        map['violationType'] as String? ?? 'MANUAL_ADJUSTMENT',
      ),
      orderId: map['orderId'] as String? ?? '',
      issuedBy: map['issuedBy'] as String? ?? 'ADMIN',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'pointsDelta': pointsDelta,
        'previousPoints': previousPoints,
        'newPoints': newPoints,
        'reason': reason,
        'violationType': violationType.code,
        'orderId': orderId,
        'issuedBy': issuedBy,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
