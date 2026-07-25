import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/incident_model.dart';

class IncidentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  CollectionReference<Map<String, dynamic>> get _incidents =>
      _db.collection('users').doc(_uid).collection('incidents');

  Stream<List<IncidentModel>> watchIncidents() {
    return _incidents.orderBy('reportedAt', descending: true).snapshots().map(
          (snap) =>
              snap.docs.map((d) => IncidentModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<int> getIncidentCount() async {
    final snap = await _incidents.count().get();
    return snap.count ?? 0;
  }

  Future<void> reportIncident(IncidentModel incident) async {
    await _incidents.add(incident.toMap());
  }

  Future<void> updateStatus(String id, IncidentStatus status) async {
    await _incidents.doc(id).update({'status': status.name});
  }

  Future<void> deleteIncident(String id) async {
    await _incidents.doc(id).delete();
  }
}
