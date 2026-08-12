import 'package:cloud_firestore/cloud_firestore.dart';

class GuardianSessionModel {
  final String sessionId;
  final String touristUid;
  final String guardianUid;

  final bool active;

  final Timestamp startedAt;
  final Timestamp? endedAt;

  GuardianSessionModel({
    required this.sessionId,
    required this.touristUid,
    required this.guardianUid,
    required this.active,
    required this.startedAt,
    this.endedAt,
  });

  factory GuardianSessionModel.fromMap(
      String id, Map<String, dynamic> data) {
    return GuardianSessionModel(
      sessionId: id,
      touristUid: data['touristUid'] ?? '',
      guardianUid: data['guardianUid'] ?? '',
      active: data['active'] ?? false,
      startedAt:
          data['startedAt'] ?? Timestamp.now(),
      endedAt: data['endedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'touristUid': touristUid,
      'guardianUid': guardianUid,
      'active': active,
      'startedAt': startedAt,
      'endedAt': endedAt,
    };
  }
}