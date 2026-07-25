import 'package:cloud_firestore/cloud_firestore.dart';

enum IncidentType { theft, medical, accident, harassment, lost, other }

enum IncidentStatus { open, inReview, resolved }

class IncidentModel {
  final String id;
  final String title;
  final String description;
  final IncidentType type;
  final IncidentStatus status;
  final double? latitude;
  final double? longitude;
  final String? address;
  final List<String> mediaUrls;
  final DateTime reportedAt;

  IncidentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.status = IncidentStatus.open,
    this.latitude,
    this.longitude,
    this.address,
    this.mediaUrls = const [],
    required this.reportedAt,
  });

  factory IncidentModel.fromMap(String id, Map<String, dynamic> map) {
    return IncidentModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: IncidentType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => IncidentType.other,
      ),
      status: IncidentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => IncidentStatus.open,
      ),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      address: map['address'],
      mediaUrls: List<String>.from(map['mediaUrls'] ?? []),
      reportedAt: (map['reportedAt'] is Timestamp)
          ? (map['reportedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type.name,
      'status': status.name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'mediaUrls': mediaUrls,
      'reportedAt': Timestamp.fromDate(reportedAt),
    };
  }
}
