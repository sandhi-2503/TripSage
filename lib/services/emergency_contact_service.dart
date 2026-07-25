import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/emergency_contact_model.dart';

class EmergencyContactService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('users').doc(_uid).collection('emergency_contacts');

  Stream<List<EmergencyContactModel>> watchContacts() {
    return _collection.orderBy('createdAt', descending: false).snapshots().map(
          (snap) => snap.docs
              .map((d) => EmergencyContactModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<List<EmergencyContactModel>> getContacts() async {
    final snap = await _collection.orderBy('createdAt').get();
    return snap.docs
        .map((d) => EmergencyContactModel.fromMap(d.id, d.data()))
        .toList();
  }

  Future<EmergencyContactModel?> getPrimaryContact() async {
    final snap =
        await _collection.where('isPrimary', isEqualTo: true).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return EmergencyContactModel.fromMap(snap.docs.first.id, snap.docs.first.data());
  }

  Future<void> addContact(EmergencyContactModel contact) async {
    if (contact.isPrimary) {
      await _clearOtherPrimaries();
    }
    await _collection.add(contact.toMap());
  }

  Future<void> updateContact(EmergencyContactModel contact) async {
    if (contact.isPrimary) {
      await _clearOtherPrimaries(exceptId: contact.id);
    }
    await _collection.doc(contact.id).update(contact.toMap());
  }

  Future<void> deleteContact(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> _clearOtherPrimaries({String? exceptId}) async {
    final snap = await _collection.where('isPrimary', isEqualTo: true).get();
    for (final doc in snap.docs) {
      if (doc.id != exceptId) {
        await doc.reference.update({'isPrimary': false});
      }
    }
  }
}
