import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuditService {
  AuditService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _entries =>
      _db.collection('audit_logs');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchRecent() =>
      _entries.orderBy('createdAt', descending: true).limit(100).snapshots();

  Future<void> record(String action, String details) async {
    await _entries.add(_entry(action, details));
  }

  void recordInTransaction(
    Transaction transaction,
    String action,
    String details,
  ) {
    transaction.set(_entries.doc(), _entry(action, details));
  }

  Map<String, dynamic> _entry(String action, String details) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to record an audit entry.');
    return {
      'action': action,
      'details': details,
      'actorUid': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
