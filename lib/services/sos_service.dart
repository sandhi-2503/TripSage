import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'emergency_contact_service.dart';
import 'location_service.dart';

enum SosStatus { ready, sending, sent, failed }

class SosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService();
  final EmergencyContactService _contactService = EmergencyContactService();

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  CollectionReference<Map<String, dynamic>> get _alerts =>
      _db.collection('users').doc(_uid).collection('sos_alerts');

  /// Triggers a full SOS flow:
  /// 1. Captures current location
  /// 2. Writes an SOS alert document (for contacts/dashboard to see)
  /// 3. Opens the phone dialer for the primary emergency contact
  Future<SosStatus> triggerSos() async {
    try {
      final location = await _locationService.getCurrentLocation();
      final primaryContact = await _contactService.getPrimaryContact();

      await _alerts.add({
        'triggeredAt': Timestamp.now(),
        'latitude': location?.latitude,
        'longitude': location?.longitude,
        'address': location?.address,
        'contactedName': primaryContact?.name,
        'contactedPhone': primaryContact?.phone,
        'status': 'sent',
      });

      if (primaryContact != null && primaryContact.phone.isNotEmpty) {
        final uri = Uri(scheme: 'tel', path: primaryContact.phone);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      }

      return SosStatus.sent;
    } catch (_) {
      return SosStatus.failed;
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchRecentAlerts({int limit = 10}) {
    return _alerts.orderBy('triggeredAt', descending: true).limit(limit).snapshots();
  }
}
