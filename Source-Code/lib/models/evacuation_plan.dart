class EvacuationPlan {
  const EvacuationPlan({
    this.primaryShelter = '',
    this.backupShelter = '',
    this.meetingPoint = '',
    this.vetClinicName = '',
    this.vetPhone = '',
    this.backupContactName = '',
    this.backupContactPhone = '',
    this.primaryRoute = '',
    this.carrierLocation = '',
    this.notes = '',
    this.updatedAtIso = '',
  });

  final String primaryShelter;
  final String backupShelter;
  final String meetingPoint;
  final String vetClinicName;
  final String vetPhone;
  final String backupContactName;
  final String backupContactPhone;
  final String primaryRoute;
  final String carrierLocation;
  final String notes;
  final String updatedAtIso;

  static const int totalCoreFields = 7;

  int get completedCoreFields {
    var count = 0;
    if (primaryShelter.trim().isNotEmpty) count++;
    if (backupShelter.trim().isNotEmpty) count++;
    if (meetingPoint.trim().isNotEmpty) count++;
    if (vetClinicName.trim().isNotEmpty && vetPhone.trim().isNotEmpty) count++;
    if (backupContactName.trim().isNotEmpty &&
        backupContactPhone.trim().isNotEmpty) {
      count++;
    }
    if (primaryRoute.trim().isNotEmpty) count++;
    if (carrierLocation.trim().isNotEmpty) count++;
    return count;
  }

  double get readinessProgress => completedCoreFields / totalCoreFields;

  bool get isComplete => completedCoreFields == totalCoreFields;

  EvacuationPlan copyWith({
    String? primaryShelter,
    String? backupShelter,
    String? meetingPoint,
    String? vetClinicName,
    String? vetPhone,
    String? backupContactName,
    String? backupContactPhone,
    String? primaryRoute,
    String? carrierLocation,
    String? notes,
    String? updatedAtIso,
  }) {
    return EvacuationPlan(
      primaryShelter: primaryShelter ?? this.primaryShelter,
      backupShelter: backupShelter ?? this.backupShelter,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      vetClinicName: vetClinicName ?? this.vetClinicName,
      vetPhone: vetPhone ?? this.vetPhone,
      backupContactName: backupContactName ?? this.backupContactName,
      backupContactPhone: backupContactPhone ?? this.backupContactPhone,
      primaryRoute: primaryRoute ?? this.primaryRoute,
      carrierLocation: carrierLocation ?? this.carrierLocation,
      notes: notes ?? this.notes,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primaryShelter': primaryShelter,
      'backupShelter': backupShelter,
      'meetingPoint': meetingPoint,
      'vetClinicName': vetClinicName,
      'vetPhone': vetPhone,
      'backupContactName': backupContactName,
      'backupContactPhone': backupContactPhone,
      'primaryRoute': primaryRoute,
      'carrierLocation': carrierLocation,
      'notes': notes,
      'updatedAtIso': updatedAtIso,
    };
  }

  factory EvacuationPlan.fromJson(Map<String, dynamic> json) {
    return EvacuationPlan(
      primaryShelter: json['primaryShelter'] as String? ?? '',
      backupShelter: json['backupShelter'] as String? ?? '',
      meetingPoint: json['meetingPoint'] as String? ?? '',
      vetClinicName: json['vetClinicName'] as String? ?? '',
      vetPhone: json['vetPhone'] as String? ?? '',
      backupContactName: json['backupContactName'] as String? ?? '',
      backupContactPhone: json['backupContactPhone'] as String? ?? '',
      primaryRoute: json['primaryRoute'] as String? ?? '',
      carrierLocation: json['carrierLocation'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      updatedAtIso: json['updatedAtIso'] as String? ?? '',
    );
  }
}
