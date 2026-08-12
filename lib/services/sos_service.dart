import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/location_model.dart';
import 'emergency_contact_service.dart';

enum SosStatus {
  ready,
  sending,
  sent,
  failed,
}

class SosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final EmergencyContactService _contactService =
      EmergencyContactService();

  String get _uid =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  CollectionReference<Map<String, dynamic>> get _alerts =>
      _db
          .collection('users')
          .doc(_uid)
          .collection('sos_alerts');

  DocumentReference<Map<String, dynamic>> get _locationDoc =>
      _db
          .collection('users')
          .doc(_uid)
          .collection('safety')
          .doc('location');

  Future<SosStatus> triggerSos() async {
    try {
      print("========== SOS STARTED ==========");

      //---------------------------------------------------------
      // 1. Read latest saved location
      //---------------------------------------------------------
      LocationModel? location;

      final locationSnapshot = await _locationDoc.get();

      if (locationSnapshot.exists &&
          locationSnapshot.data() != null) {
        location = LocationModel.fromMap(
          locationSnapshot.data()!,
        );

        print("Location Found");
        print(location.latitude);
        print(location.longitude);
      } else {
        print("No location document found.");
      }

      //---------------------------------------------------------
      // 2. Read Primary Contact
      //---------------------------------------------------------
      final primaryContact =
          await _contactService.getPrimaryContact();

      if (primaryContact == null) {
        print("No Primary Contact Found");
      } else {
        print(
            "Primary Contact : ${primaryContact.name}");
      }

      //---------------------------------------------------------
      // 3. Save SOS Alert
      //---------------------------------------------------------
      await _alerts.add({
        "triggeredAt": Timestamp.now(),

        "latitude": location?.latitude,

        "longitude": location?.longitude,

        "address": location?.address,

        "contactedName": primaryContact?.name,

        "contactedPhone": primaryContact?.phone,

        "status": "sent",
      });

      print("SOS Alert Saved Successfully");

      //---------------------------------------------------------
      // 4. Open Phone Dialer
      //---------------------------------------------------------
      if (primaryContact != null &&
          primaryContact.phone.isNotEmpty) {
        final Uri uri = Uri(
          scheme: "tel",
          path: primaryContact.phone,
        );

        if (await canLaunchUrl(uri)) {
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );

          print("Dialer Opened");
        } else {
          print("Cannot launch phone dialer.");
        }
      }

      print("========== SOS COMPLETED ==========");

      return SosStatus.sent;
    } catch (e, stackTrace) {
      print("========== SOS ERROR ==========");
      print(e);
      print(stackTrace);
      print("===============================");

      return SosStatus.failed;
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchRecentAlerts({
    int limit = 10,
  }) {
    return _alerts
        .orderBy(
          "triggeredAt",
          descending: true,
        )
        .limit(limit)
        .snapshots();
  }
}