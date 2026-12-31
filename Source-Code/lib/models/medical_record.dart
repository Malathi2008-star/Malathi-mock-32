enum MedicalRecordType {
  vaccination('Vaccination'),
  checkup('Checkup'),
  medication('Medication'),
  surgery('Surgery'),
  allergy('Allergy'),
  labResult('Lab Result');

  const MedicalRecordType(this.label);

  final String label;

  static MedicalRecordType fromName(String? value) {
    for (final type in MedicalRecordType.values) {
      if (type.name == value) {
        return type;
      }
    }
    return MedicalRecordType.checkup;
  }
}

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.type,
    required this.date,
    this.nextDueDate = '',
    this.vetName = '',
    this.clinicName = '',
    this.dosage = '',
    this.notes = '',
  });

  final String id;
  final String petId;
  final String title;
  final MedicalRecordType type;
  final String date;
  final String nextDueDate;
  final String vetName;
  final String clinicName;
  final String dosage;
  final String notes;

  bool get hasDueDate => nextDueDate.trim().isNotEmpty;

  MedicalRecord copyWith({
    String? id,
    String? petId,
    String? title,
    MedicalRecordType? type,
    String? date,
    String? nextDueDate,
    String? vetName,
    String? clinicName,
    String? dosage,
    String? notes,
  }) {
    return MedicalRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      type: type ?? this.type,
      date: date ?? this.date,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      vetName: vetName ?? this.vetName,
      clinicName: clinicName ?? this.clinicName,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'title': title,
      'type': type.name,
      'date': date,
      'nextDueDate': nextDueDate,
      'vetName': vetName,
      'clinicName': clinicName,
      'dosage': dosage,
      'notes': notes,
    };
  }

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id: json['id'] as String? ?? '',
      petId: json['petId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: MedicalRecordType.fromName(json['type'] as String?),
      date: json['date'] as String? ?? '',
      nextDueDate: json['nextDueDate'] as String? ?? '',
      vetName: json['vetName'] as String? ?? '',
      clinicName: json['clinicName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}
