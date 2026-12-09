import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/conduct_report.dart';
import '../models/demerit_log.dart';
import '../models/market_order.dart';
import 'audit_service.dart';
import 'demerit_service.dart';

class ConductReportService {
  final _db = FirebaseFirestore.instance;
  final _demerits = DemeritService();
  final _audit = AuditService();

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection('conduct_reports');

  String get _actorUid {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to continue.');
    return uid;
  }

  Future<void> submit({
    required String orderId,
    required ConductReportKind kind,
    required String reason,
  }) async {
    final uid = _actorUid;
    final details = reason.trim();
    if (details.length < 10 || details.length > 1000) {
      throw ArgumentError('Describe what happened in 10–1000 characters.');
    }
    final orderRef = _db.collection('orders').doc(orderId);
    final reportRef = _reports.doc('${kind.name}_${uid}_$orderId');
    await _db.runTransaction((tx) async {
      final orderDoc = await tx.get(orderRef);
      final data = orderDoc.data();
      if (data == null) throw StateError('This order is unavailable.');
      final order = MarketOrder.fromMap(orderDoc.id, data);
      final targetUid = switch (kind) {
        ConductReportKind.fraud when order.buyerId == uid => order.sellerId,
        ConductReportKind.transporter
            when order.sellerId == uid &&
                order.fulfillment == 'delivery' &&
                (order.isDispatched || order.isDelivered) => order.transporterId,
        _ => '',
      };
      if (targetUid.isEmpty || targetUid == uid) {
        throw StateError('There is no eligible party to report for this order.');
      }
      if ((await tx.get(reportRef)).exists) {
        throw StateError('You have already submitted this report for this order.');
      }
      tx.set(reportRef, {
        'orderId': orderId,
        'reporterUid': uid,
        'targetUid': targetUid,
        'kind': kind.name,
        'reason': details,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<ConductReport>> watchForAdmin() => _watch(_reports);

  Stream<List<ConductReport>> watchFiled(String uid) =>
      _watch(_reports.where('reporterUid', isEqualTo: uid));

  Stream<List<ConductReport>> watchReceived(String uid) =>
      _watch(_reports.where('targetUid', isEqualTo: uid));

  Stream<List<ConductReport>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots().map((snapshot) => snapshot.docs
          .map((doc) => ConductReport.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((left, right) {
          if (left.isPending != right.isPending) return left.isPending ? -1 : 1;
          return (right.createdAt?.millisecondsSinceEpoch ?? 0)
              .compareTo(left.createdAt?.millisecondsSinceEpoch ?? 0);
        }));

  Future<void> review(
    ConductReport report, {
    required int points,
    required String note,
  }) async {
    final uid = _actorUid;
    final decision = note.trim();
    if (points < 0 || points > DemeritService.banThreshold ||
        decision.length < 3 || decision.length > 1000) {
      throw ArgumentError('Enter a decision reason and 0–5 points.');
    }
    final ref = _reports.doc(report.id);

    Future<void> verifyPending(Transaction tx) async {
      final snapshot = await tx.get(ref);
      final data = snapshot.data();
      if (data == null || data['status'] != 'pending' ||
          data['targetUid'] != report.targetUid || data['orderId'] != report.orderId) {
        throw StateError('This report is no longer pending. Refresh the queue.');
      }
    }

    void saveDecision(Transaction tx) {
      final approved = points > 0;
      tx.update(ref, {
        'status': approved ? 'approved' : 'dismissed',
        'points': points,
        'reviewNote': decision,
        'reviewerUid': uid,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      _audit.recordInTransaction(
        tx,
        approved ? 'CONDUCT_REPORT_APPROVED' : 'CONDUCT_REPORT_DISMISSED',
        'Order ${report.orderId} • report ${report.id} • $points points • $decision',
      );
    }

    if (points == 0) {
      await _db.runTransaction((tx) async {
        await verifyPending(tx);
        saveDecision(tx);
      });
      return;
    }

    await _demerits.issueDemeritPoints(
      userId: report.targetUid,
      points: points,
      orderId: report.orderId,
      reason: decision,
      violationType: report.kind == ConductReportKind.fraud
          ? DemeritViolationType.disputeApproved
          : DemeritViolationType.manualAdjustment,
      issuedBy: uid,
      validateRequest: verifyPending,
      recordAudit: saveDecision,
    );
  }
}
