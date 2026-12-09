import 'package:cloud_firestore/cloud_firestore.dart';

enum ConductReportKind {
  fraud,
  transporter;

  String get label => switch (this) {
    fraud => 'Suspected order fraud',
    transporter => 'Transporter conduct',
  };
}

class ConductReport {
  const ConductReport({
    required this.id,
    required this.orderId,
    required this.reporterUid,
    required this.targetUid,
    required this.kind,
    required this.reason,
    required this.status,
    required this.createdAt,
    required this.reviewNote,
    required this.points,
  });

  final String id;
  final String orderId;
  final String reporterUid;
  final String targetUid;
  final ConductReportKind kind;
  final String reason;
  final String status;
  final DateTime? createdAt;
  final String reviewNote;
  final int points;

  bool get isPending => status == 'pending';
  String get statusLabel => switch (status) {
    'approved' => 'Approved • +$points points',
    'dismissed' => 'Dismissed',
    _ => 'Awaiting review',
  };

  factory ConductReport.fromMap(String id, Map<String, dynamic> data) {
    final timestamp = data['createdAt'];
    return ConductReport(
      id: id,
      orderId: data['orderId'] as String,
      reporterUid: data['reporterUid'] as String,
      targetUid: data['targetUid'] as String,
      kind: ConductReportKind.values.byName(data['kind'] as String),
      reason: data['reason'] as String,
      status: data['status'] as String,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
      reviewNote: data['reviewNote'] as String? ?? '',
      points: data['points'] as int? ?? 0,
    );
  }
}
