import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';

class GeofenceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  CollectionReference<Map<String, dynamic>> get _zones =>
      _db.collection('users').doc(_uid).collection('geofence_zones');

  Stream<List<GeofenceZoneModel>> watchZones() {
    return _zones.snapshots().map(
          (snap) => snap.docs
              .map((d) => GeofenceZoneModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> addZone(GeofenceZoneModel zone) async {
    await _zones.add(zone.toMap());
  }

  Future<void> updateZone(GeofenceZoneModel zone) async {
    await _zones.doc(zone.id).update(zone.toMap());
  }

  Future<void> deleteZone(String id) async {
    await _zones.doc(id).delete();
  }

  Future<void> setZoneActive(String id, bool isActive) async {
    await _zones.doc(id).update({'isActive': isActive});
  }

  /// Returns true if [position] is inside the given [zone].
  bool isInsideZone(Position position, GeofenceZoneModel zone) {
    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      zone.latitude,
      zone.longitude,
    );
    return distance <= zone.radiusMeters;
  }

  /// Checks the current position against all active zones and returns
  /// the zones the user has exited (useful for triggering alerts).
  Future<List<GeofenceZoneModel>> checkExitedZones() async {
    final position = await Geolocator.getCurrentPosition();
    final snap = await _zones.where('isActive', isEqualTo: true).get();
    final zones =
        snap.docs.map((d) => GeofenceZoneModel.fromMap(d.id, d.data())).toList();
    return zones.where((z) => !isInsideZone(position, z)).toList();
  }
}
