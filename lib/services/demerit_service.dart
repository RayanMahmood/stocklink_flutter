import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../models/demerit_appeal.dart';
import '../models/demerit_log.dart';
import 'audit_service.dart';

/// StockLink Demerit Point System Service
/// Handles risk monitoring, demerit point issuance/deduction, ban eligibility,
/// dispute penalty attribution, and late delivery enforcement.
class DemeritService {
  DemeritService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final Uuid _uuid = const Uuid();

  /// Maximum allowed demerit points before an account becomes ban-eligible.
  static const int banThreshold = 5;

  /// Consecutive delivery refusal limit before suspension warning.
  static const int consecutiveRefusalsThreshold = 3;

  /// Issue demerit points to a target user account with atomic updates & audit logging.
  Future<int> issueDemeritPoints({
    required String userId,
    int points = 1,
    required String reason,
    DemeritViolationType violationType = DemeritViolationType.manualAdjustment,
    String orderId = '',
    String issuedBy = 'ADMIN',
    bool autoBanIfThresholdExceeded = false,
    Future<void> Function(Transaction)? validateRequest,
    void Function(Transaction)? recordAudit,
  }) async {
    final userRef = _db.collection('users').doc(userId);
    final logRef = _db.collection('demerit_logs').doc(_uuid.v4());

    int updatedPoints = 0;

    await _db.runTransaction((transaction) async {
      final userDoc = await transaction.get(userRef);
      if (!userDoc.exists) {
        throw Exception('Target user with UID $userId does not exist.');
      }

      final userData = userDoc.data()!;
      final currentPoints = (userData['demeritPoints'] as num? ?? 0).toInt();
      final currentStatus = userData['approvalStatus'] as String? ?? 'approved';
      final userName = userData['displayName'] as String? ??
          userData['businessName'] as String? ??
          'User';
      final userRole = userData['role'] as String? ?? '';

      updatedPoints = currentPoints + points;
      if (updatedPoints < 0) updatedPoints = 0;

      final updateMap = <String, dynamic>{
        'demeritPoints': updatedPoints,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Automatically flag or ban account if threshold is crossed and option enabled
      if (autoBanIfThresholdExceeded &&
          updatedPoints >= banThreshold &&
          currentStatus != 'banned') {
        updateMap['approvalStatus'] = 'banned';
        updateMap['bannedAt'] = FieldValue.serverTimestamp();
        updateMap['banReason'] =
            'Automated system ban: Exceeded demerit point threshold ($updatedPoints/$banThreshold).';
      }

      if (validateRequest != null) await validateRequest(transaction);
      transaction.update(userRef, updateMap);

      // Create Demerit Audit Log Entry
      transaction.set(logRef, {
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'pointsDelta': updatedPoints - currentPoints,
        'previousPoints': currentPoints,
        'newPoints': updatedPoints,
        'reason': reason,
        'violationType': violationType.code,
        'orderId': orderId,
        'issuedBy': issuedBy,
        'createdAt': FieldValue.serverTimestamp(),
      });
      recordAudit?.call(transaction);
    });

    // Log admin action if applicable
    try {
      await _db.collection('admin_logs').add({
        'action': points < 0 ? 'DEMERIT_DEDUCTED' : 'DEMERIT_ISSUED',
        'details':
            'Adjusted demerit balance for $userId by $points. Reason: $reason',
        'targetUid': userId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Admin log write notice: $e');
    }

    return updatedPoints;
  }

  /// Deduct demerit points from a user account (clamped to 0 minimum).
  Future<int> deductDemeritPoints({
    required String userId,
    int points = 1,
    required String reason,
    String issuedBy = 'ADMIN',
  }) async {
    final userRef = _db.collection('users').doc(userId);
    final logRef = _db.collection('demerit_logs').doc(_uuid.v4());

    int updatedPoints = 0;

    await _db.runTransaction((transaction) async {
      final userDoc = await transaction.get(userRef);
      if (!userDoc.exists) {
        throw Exception('Target user with UID $userId does not exist.');
      }

      final userData = userDoc.data()!;
      final currentPoints = (userData['demeritPoints'] as num? ?? 0).toInt();
      final userName = userData['displayName'] as String? ??
          userData['businessName'] as String? ??
          'User';
      final userRole = userData['role'] as String? ?? '';

      updatedPoints = (currentPoints - points).clamp(0, 9999);

      transaction.update(userRef, {
        'demeritPoints': updatedPoints,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create Demerit Audit Log Entry
      transaction.set(logRef, {
        'userId': userId,
        'userName': userName,
        'userRole': userRole,
        'pointsDelta': -points,
        'previousPoints': currentPoints,
        'newPoints': updatedPoints,
        'reason': reason,
        'violationType': DemeritViolationType.deduction.code,
        'issuedBy': issuedBy,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return updatedPoints;
  }

  /// Set exact demerit point total for a user (optimized for instant UI responsiveness).
  Future<void> setDemeritPoints({
    required String userId,
    required int newPoints,
    required String reason,
    String issuedBy = 'ADMIN',
  }) async {
    final clampedPoints = newPoints < 0 ? 0 : newPoints;
    final userRef = _db.collection('users').doc(userId);

    // 1. Instant direct update on Firestore document
    await userRef.set({
      'demeritPoints': clampedPoints,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 2. Non-blocking audit log creation in background
    final logRef = _db.collection('demerit_logs').doc(_uuid.v4());
    logRef.set({
      'userId': userId,
      'userName': 'User',
      'userRole': '',
      'pointsDelta': 0,
      'previousPoints': 0,
      'newPoints': clampedPoints,
      'reason': reason,
      'violationType': DemeritViolationType.manualAdjustment.code,
      'issuedBy': issuedBy,
      'createdAt': FieldValue.serverTimestamp(),
    }).catchError((e) {
      debugPrint('Demerit audit log notice: $e');
    });
  }

  /// Toggle suspension / ban status of a user account.
  Future<void> toggleUserBan({
    required String userId,
    required bool banUser,
    String reason = '',
  }) async {
    final userRef = _db.collection('users').doc(userId);
    final newStatus = banUser ? 'banned' : 'approved';

    await userRef.set({
      'approvalStatus': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
      if (banUser) ...{
        'bannedAt': FieldValue.serverTimestamp(),
        'banReason': reason.isNotEmpty
            ? reason
            : 'Suspended by StockLink Administration due to demerit violations.',
      },
    }, SetOptions(merge: true));

    try {
      await _db.collection('admin_logs').add({
        'action': banUser ? 'ACCOUNT_BANNED' : 'ACCOUNT_UNBANNED',
        'details':
            '${banUser ? "Banned" : "Unbanned"} user UID: $userId. ${reason.isNotEmpty ? "Reason: $reason" : ""}',
        'targetUid': userId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Admin log write notice: $e');
    }
  }

  /// Process return dispute approval by penalizing the target supplier with +1 Demerit Point.
  Future<void> processDisputeApproval({
    required String disputeDocId,
    required String requestId,
    required String targetSupplierName,
  }) async {
    // 1. Update dispute document status
    await _db.collection('disputes').doc(disputeDocId).set({
      'status': 'RETURN_APPROVED',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 2. Find matching target supplier accounts by businessName or displayName
    final snap = await _db
        .collection('users')
        .where('businessName', isEqualTo: targetSupplierName)
        .get();

    final docs = snap.docs.isNotEmpty
        ? snap.docs
        : (await _db
                .collection('users')
                .where('displayName', isEqualTo: targetSupplierName)
                .get())
            .docs;

    for (final doc in docs) {
      await issueDemeritPoints(
        userId: doc.id,
        points: 1,
        reason:
            'Approved return claim $requestId filed against supplier $targetSupplierName.',
        violationType: DemeritViolationType.disputeApproved,
        orderId: requestId,
        issuedBy: 'ADMIN_DISPUTE_PANEL',
      );
    }
  }

  /// Process driver penalty for late delivery (+1 Demerit Point & log).
  Future<void> processDriverLateDeliveryPenalty({
    required String driverUid,
    required String driverName,
    String orderId = '',
  }) async {
    await issueDemeritPoints(
      userId: driverUid,
      points: 1,
      reason:
          'Issued late delivery penalty & salary deduction to driver $driverName',
      violationType: DemeritViolationType.lateDelivery,
      orderId: orderId,
      issuedBy: 'ADMIN_FLEET_MONITOR',
    );
  }

  /// Stream of demerit penalty audit logs for a specific user.
  Stream<List<DemeritLog>> watchDemeritLogsForUser(String userId) {
    return _db
        .collection('demerit_logs')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final logs = snapshot.docs
          .map((doc) => DemeritLog.fromMap(doc.id, doc.data()))
          .toList();
      logs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return logs;
    });
  }

  /// Stream of all demerit logs across the system for Admin audit.
  Stream<List<DemeritLog>> watchAllDemeritLogs() {
    return _db.collection('demerit_logs').snapshots().map((snapshot) {
      final logs = snapshot.docs
          .map((doc) => DemeritLog.fromMap(doc.id, doc.data()))
          .toList();
      logs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return logs;
    });
  }

  /// Submit an appeal request for demerit points removal.
  Future<void> submitDemeritAppeal({
    required AppUser user,
    required String reason,
  }) async {
    final details = reason.trim();
    if (details.length < 10 || details.length > 1000) {
      throw ArgumentError('Use 10–1000 characters for your appeal.');
    }
    final appealId = _uuid.v4();
    final appealRef = _db.collection('demerit_appeals').doc(appealId);

    await appealRef.set({
      'userId': user.uid,
      'userName': user.businessName.isNotEmpty ? user.businessName : user.displayName,
      'userRole': user.role,
      'currentDemerits': user.demeritPoints,
      'reason': details,
      'status': 'PENDING',
      'adminNotes': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Process an appeal request review by Admin (Approve & remove points, or Reject).
  Future<void> processAppealReview({
    required String appealId,
    required String userId,
    required bool approve,
    int pointsToRemove = 1,
    String adminNotes = '',
  }) async {
    final appealRef = _db.collection('demerit_appeals').doc(appealId);
    final note = adminNotes.trim();
    if (note.length < 3 || note.length > 1000 || pointsToRemove < 1 ||
        pointsToRemove > banThreshold) {
      throw ArgumentError('Enter a decision reason and a valid deduction.');
    }
    final audit = AuditService(firestore: _db);

    Future<void> checkPending(Transaction tx) async {
      final data = (await tx.get(appealRef)).data();
      if (data == null || data['status'] != 'PENDING' || data['userId'] != userId) {
        throw StateError('This appeal is no longer pending.');
      }
      if (approve) {
        final account = await tx.get(_db.collection('users').doc(userId));
        if ((account.data()?['demeritPoints'] as num? ?? 0) < pointsToRemove) {
          throw StateError('The account no longer has enough points to remove.');
        }
      }
    }

    void recordDecision(Transaction tx) {
      tx.update(appealRef, {
        'status': approve ? 'APPROVED' : 'REJECTED',
        'adminNotes': note,
        'updatedAt': FieldValue.serverTimestamp(),
        'pointsRemoved': approve ? pointsToRemove : 0,
      });
      audit.recordInTransaction(tx,
        approve ? 'DEMERIT_APPEAL_APPROVED' : 'DEMERIT_APPEAL_REJECTED',
        'Appeal $appealId • $note',
      );
    }

    if (!approve) {
      await _db.runTransaction((tx) async {
        await checkPending(tx);
        recordDecision(tx);
      });
      return;
    }
    await issueDemeritPoints(
      userId: userId,
      points: -pointsToRemove,
      reason: note,
      violationType: DemeritViolationType.deduction,
      issuedBy: 'ADMIN_APPEAL_REVIEW',
      validateRequest: checkPending,
      recordAudit: recordDecision,
    );
  }

  /// Watch pending & historical demerit appeal requests for Admin.
  Stream<List<DemeritAppeal>> watchAllDemeritAppeals() {
    return _db.collection('demerit_appeals').snapshots().map((snapshot) {
      final appeals = snapshot.docs
          .map((doc) => DemeritAppeal.fromMap(doc.id, doc.data()))
          .toList();
      appeals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return appeals;
    });
  }

  /// Watch demerit appeal requests submitted by a specific user.
  Stream<List<DemeritAppeal>> watchUserDemeritAppeals(String userId) {
    return _db
        .collection('demerit_appeals')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final appeals = snapshot.docs
          .map((doc) => DemeritAppeal.fromMap(doc.id, doc.data()))
          .toList();
      appeals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return appeals;
    });
  }
}
