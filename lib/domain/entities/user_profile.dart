import 'mobility_aid_type.dart';

/// Profile and safety information for navigation and emergencies.
/// Stored locally in the demo; sync to your backend for production.
class UserProfile {
  const UserProfile({
    required this.email,
    required this.displayName,
    required this.userPhone,
    required this.emergencyContactName,
    required this.emergencyContactRelationship,
    required this.emergencyContactPhone,
    this.secondaryEmergencyName,
    this.secondaryEmergencyPhone,
    required this.visualConditionDescription,
    required this.mobilityAid,
    this.prefersExtraVerbalDetail = true,
    this.prefersReducedMotionUi = false,
    this.allergiesOrMedicalNotes,
  });

  final String email;
  final String displayName;

  /// User's own number (callbacks, account recovery).
  final String userPhone;

  final String emergencyContactName;
  final String emergencyContactRelationship;
  final String emergencyContactPhone;
  final String? secondaryEmergencyName;
  final String? secondaryEmergencyPhone;

  /// How the person describes their vision (e.g. totally blind, low vision).
  final String visualConditionDescription;
  final MobilityAidType mobilityAid;

  /// Extra spoken detail for turns and obstacles.
  final bool prefersExtraVerbalDetail;

  /// Reduce animations for vestibular sensitivity.
  final bool prefersReducedMotionUi;

  /// Optional notes for first responders (allergies, conditions). Keep voluntary.
  final String? allergiesOrMedicalNotes;

  UserProfile copyWith({
    String? email,
    String? displayName,
    String? userPhone,
    String? emergencyContactName,
    String? emergencyContactRelationship,
    String? emergencyContactPhone,
    String? secondaryEmergencyName,
    String? secondaryEmergencyPhone,
    String? visualConditionDescription,
    MobilityAidType? mobilityAid,
    bool? prefersExtraVerbalDetail,
    bool? prefersReducedMotionUi,
    String? allergiesOrMedicalNotes,
  }) {
    return UserProfile(
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      userPhone: userPhone ?? this.userPhone,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactRelationship:
          emergencyContactRelationship ?? this.emergencyContactRelationship,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      secondaryEmergencyName:
          secondaryEmergencyName ?? this.secondaryEmergencyName,
      secondaryEmergencyPhone:
          secondaryEmergencyPhone ?? this.secondaryEmergencyPhone,
      visualConditionDescription:
          visualConditionDescription ?? this.visualConditionDescription,
      mobilityAid: mobilityAid ?? this.mobilityAid,
      prefersExtraVerbalDetail:
          prefersExtraVerbalDetail ?? this.prefersExtraVerbalDetail,
      prefersReducedMotionUi:
          prefersReducedMotionUi ?? this.prefersReducedMotionUi,
      allergiesOrMedicalNotes:
          allergiesOrMedicalNotes ?? this.allergiesOrMedicalNotes,
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'displayName': displayName,
    'userPhone': userPhone,
    'emergencyContactName': emergencyContactName,
    'emergencyContactRelationship': emergencyContactRelationship,
    'emergencyContactPhone': emergencyContactPhone,
    'secondaryEmergencyName': secondaryEmergencyName,
    'secondaryEmergencyPhone': secondaryEmergencyPhone,
    'visualConditionDescription': visualConditionDescription,
    'mobilityAid': mobilityAid.name,
    'prefersExtraVerbalDetail': prefersExtraVerbalDetail,
    'prefersReducedMotionUi': prefersReducedMotionUi,
    'allergiesOrMedicalNotes': allergiesOrMedicalNotes,
  };

  static UserProfile fromJson(Map<String, dynamic> json) {
    return UserProfile(
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      userPhone: json['userPhone'] as String? ?? '',
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactRelationship:
          json['emergencyContactRelationship'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      secondaryEmergencyName: json['secondaryEmergencyName'] as String?,
      secondaryEmergencyPhone: json['secondaryEmergencyPhone'] as String?,
      visualConditionDescription:
          json['visualConditionDescription'] as String? ?? '',
      mobilityAid: MobilityAidType.values.firstWhere(
        (e) => e.name == json['mobilityAid'],
        orElse: () => MobilityAidType.none,
      ),
      prefersExtraVerbalDetail:
          json['prefersExtraVerbalDetail'] as bool? ?? true,
      prefersReducedMotionUi: json['prefersReducedMotionUi'] as bool? ?? false,
      allergiesOrMedicalNotes: json['allergiesOrMedicalNotes'] as String?,
    );
  }
}
