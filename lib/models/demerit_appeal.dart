import 'package:cloud_firestore/cloud_firestore.dart';

/// Demerit Penalty Appeal Request Model
class DemeritAppeal {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String userEmail;
  final int currentDemerits;
  final String reason;
  final String status; // 'PENDING', 'APPROVED', 'REJECTED'
  final String adminNotes;
  final DateTime createdAt;

  const DemeritAppeal({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.userEmail,
    required this.currentDemerits,
    required this.reason,
    this.status = 'PENDING',
    this.adminNotes = '',
    required this.createdAt,
  });

  factory DemeritAppeal.fromMap(String id, Map<String, dynamic> map) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      return DateTime.now();
    }

    return DemeritAppeal(
      id: id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'User',
      userRole: map['userRole'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      currentDemerits: (map['currentDemerits'] as num? ?? 0).toInt(),
      reason: map['reason'] as String? ?? '',
      status: (map['status'] as String? ?? 'PENDING').toUpperCase(),
      adminNotes: map['adminNotes'] as String? ?? '',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'userEmail': userEmail,
        'currentDemerits': currentDemerits,
        'reason': reason,
        'status': status,
        'adminNotes': adminNotes,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
