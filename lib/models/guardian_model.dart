import 'package:cloud_firestore/cloud_firestore.dart';

class GuardianModel {
  final String id;
  final String guardianName;
  final String guardianPhone;
  final String guardianEmail;
  final String relationship;

  // If guardian also uses TripSage
  final String? guardianUid;

  // Automatically detected
  final bool hasTripSage;

  // Active / Inactive
  final bool isActive;

  final Timestamp createdAt;

  GuardianModel({
    required this.id,
    required this.guardianName,
    required this.guardianPhone,
    required this.guardianEmail,
    required this.relationship,
    this.guardianUid,
    required this.hasTripSage,
    required this.isActive,
    required this.createdAt,
  });

  factory GuardianModel.fromMap(
      String id, Map<String, dynamic> data) {
    return GuardianModel(
      id: id,
      guardianName: data['guardianName'] ?? '',
      guardianPhone: data['guardianPhone'] ?? '',
      guardianEmail: data['guardianEmail'] ?? '',
      relationship: data['relationship'] ?? '',
      guardianUid: data['guardianUid'],
      hasTripSage: data['hasTripSage'] ?? false,
      isActive: data['isActive'] ?? false,
      createdAt:
          data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'guardianName': guardianName,
      'guardianPhone': guardianPhone,
      'guardianEmail': guardianEmail,
      'relationship': relationship,
      'guardianUid': guardianUid,
      'hasTripSage': hasTripSage,
      'isActive': isActive,
      'createdAt': createdAt,
    };
  }

  GuardianModel copyWith({
    String? id,
    String? guardianName,
    String? guardianPhone,
    String? guardianEmail,
    String? relationship,
    String? guardianUid,
    bool? hasTripSage,
    bool? isActive,
    Timestamp? createdAt,
  }) {
    return GuardianModel(
      id: id ?? this.id,
      guardianName: guardianName ?? this.guardianName,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      guardianEmail: guardianEmail ?? this.guardianEmail,
      relationship: relationship ?? this.relationship,
      guardianUid: guardianUid ?? this.guardianUid,
      hasTripSage: hasTripSage ?? this.hasTripSage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}