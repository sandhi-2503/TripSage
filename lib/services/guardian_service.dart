import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/guardian_model.dart';

class GuardianService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _guardianDoc =>
      _db.collection('users').doc(_uid).collection('guardian').doc('details');

  CollectionReference<Map<String, dynamic>> get _sessionCollection =>
      _db.collection('users').doc(_uid).collection('guardian_sessions');

  // ===========================
  // SAVE GUARDIAN
  // ===========================

  Future<void> saveGuardian(GuardianModel guardian) async {
    await _guardianDoc.set(guardian.toMap());
  }

  // ===========================
  // GET GUARDIAN
  // ===========================

  Future<GuardianModel?> getGuardian() async {
    final doc = await _guardianDoc.get();

    if (!doc.exists) return null;

    return GuardianModel.fromMap(
      doc.id,
      doc.data()!,
    );
  }

  // ===========================
  // UPDATE GUARDIAN
  // ===========================

  Future<void> updateGuardian(GuardianModel guardian) async {
    await _guardianDoc.update(
      guardian.toMap(),
    );
  }

  // ===========================
  // DELETE GUARDIAN
  // ===========================

  Future<void> deleteGuardian() async {
    await _guardianDoc.delete();
  }

  // ===========================
  // CHECK IF GUARDIAN EXISTS
  // ===========================

  Future<bool> hasGuardian() async {
    final doc = await _guardianDoc.get();

    return doc.exists;
  }

  // ===========================
  // START GUARDIAN MODE
  // ===========================

  Future<void> startGuardianMode() async {
    final guardian = await getGuardian();

    if (guardian == null) {
      throw Exception("Guardian not configured.");
    }

    await _guardianDoc.update({
      "isActive": true,
    });

    await _sessionCollection.add({
      "guardianUid": guardian.guardianUid,
      "guardianName": guardian.guardianName,
      "touristUid": _uid,
      "active": true,
      "startedAt": Timestamp.now(),
      "endedAt": null,
    });
  }

  // ===========================
  // STOP GUARDIAN MODE
  // ===========================

  Future<void> stopGuardianMode() async {
    await _guardianDoc.update({
      "isActive": false,
    });

    final session = await _sessionCollection
        .where("active", isEqualTo: true)
        .limit(1)
        .get();

    if (session.docs.isNotEmpty) {
      await session.docs.first.reference.update({
        "active": false,
        "endedAt": Timestamp.now(),
      });
    }
  }

  // ===========================
  // WATCH GUARDIAN
  // ===========================

  Stream<GuardianModel?> watchGuardian() {
    return _guardianDoc.snapshots().map((doc) {
      if (!doc.exists) return null;

      return GuardianModel.fromMap(
        doc.id,
        doc.data()!,
      );
    });
  }
}