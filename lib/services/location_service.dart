import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';

/// Handles device geolocation permissions, live tracking, and syncing
/// the user's latest known location to Firestore so it can be shared
/// with emergency contacts and shown on the Safety Center status card.
class LocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription<Position>? _positionSub;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  DocumentReference<Map<String, dynamic>> get _locationDoc =>
      _db.collection('users').doc(_uid).collection('safety').doc('location');

  Future<bool> ensurePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return false;
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<LocationModel?> getCurrentLocation() async {
    final ok = await ensurePermission();
    if (!ok) return null;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final model = LocationModel(
      latitude: pos.latitude,
      longitude: pos.longitude,
      address: 'Lat ${pos.latitude.toStringAsFixed(4)}, '
          'Lng ${pos.longitude.toStringAsFixed(4)}',
      accuracy: pos.accuracy,
      updatedAt: DateTime.now(),
    );
    await _locationDoc.set(model.toMap());
    return model;
  }

  Stream<LocationModel?> watchSavedLocation() {
    return _locationDoc.snapshots().map(
          (doc) => doc.exists ? LocationModel.fromMap(doc.data()!) : null,
        );
  }

  /// Starts continuous live tracking, pushing updates to Firestore
  /// roughly every 25 meters of movement.
  Future<void> startLiveTracking({void Function(LocationModel)? onUpdate}) async {
    final ok = await ensurePermission();
    if (!ok) return;

    await stopLiveTracking();
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 25,
    );
    _positionSub =
        Geolocator.getPositionStream(locationSettings: settings).listen((pos) async {
      final model = LocationModel(
        latitude: pos.latitude,
        longitude: pos.longitude,
        address: 'Lat ${pos.latitude.toStringAsFixed(4)}, '
            'Lng ${pos.longitude.toStringAsFixed(4)}',
        accuracy: pos.accuracy,
        updatedAt: DateTime.now(),
      );
      await _locationDoc.set(model.toMap());
      onUpdate?.call(model);
    });
  }

  Future<void> stopLiveTracking() async {
    await _positionSub?.cancel();
    _positionSub = null;
  }

  bool get isTracking => _positionSub != null;

  void dispose() {
    _positionSub?.cancel();
  }
}
