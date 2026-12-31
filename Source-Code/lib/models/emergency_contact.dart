enum ContactCategory {
  vet('Vet'),
  rescue('Rescue'),
  poisonControl('Poison Control'),
  family('Family / Neighbor'),
  authority('Local Authority'),
  other('Other');

  const ContactCategory(this.label);

  final String label;

  static ContactCategory fromName(String? value) {
    for (final category in ContactCategory.values) {
      if (category.name == value) {
        return category;
      }
    }
    return ContactCategory.other;
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.category,
    this.altPhone = '',
    this.availability = '24/7',
    this.notes = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final String altPhone;
  final String availability;
  final ContactCategory category;
  final String notes;
  final bool isCustom;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'altPhone': altPhone,
      'availability': availability,
      'category': category.name,
      'notes': notes,
      'isCustom': isCustom,
    };
  }

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      altPhone: json['altPhone'] as String? ?? '',
      availability: json['availability'] as String? ?? '24/7',
      category: ContactCategory.fromName(json['category'] as String?),
      notes: json['notes'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

abstract final class EmergencyContactDefaults {
  /// Clearly marked sample listings so users can preview the contact card
  /// offline and replace or add their verified local emergency numbers.
  static const List<EmergencyContact> sampleContacts = [
    EmergencyContact(
      id: 'sample_contact_vet_hotline',
      name: '24/7 Emergency Vet Desk (Sample)',
      role: 'Triage & urgent trauma care',
      phone: '+91 422 200 1122',
      availability: '24/7',
      category: ContactCategory.vet,
      notes: 'Sample listing — save your primary vet hospital hotline.',
    ),
    EmergencyContact(
      id: 'sample_contact_poison',
      name: 'Pet Poison Guidance Line (Sample)',
      role: 'Toxin & ingestion consultation',
      phone: '+91 422 200 9988',
      availability: '24/7',
      category: ContactCategory.poisonControl,
      notes: 'Keep product wrapper, dose estimate, and ingestion time ready.',
    ),
    EmergencyContact(
      id: 'sample_contact_rescue',
      name: 'Animal Rescue & Ambulance (Sample)',
      role: 'Flood, fire & stray pet rescue',
      phone: '+91 422 200 4455',
      availability: '24/7 during alerts',
      category: ContactCategory.rescue,
      notes: 'Share exact landmark, floor level, and number of pets.',
    ),
    EmergencyContact(
      id: 'sample_contact_disaster',
      name: 'Local Disaster Control Room (Sample)',
      role: 'Evacuation & shelter advisories',
      phone: '1077',
      availability: '24/7',
      category: ContactCategory.authority,
      notes: 'Public helpline placeholder — verify your district emergency number.',
    ),
    EmergencyContact(
      id: 'sample_contact_backup',
      name: 'Trusted Neighbor Backup (Sample)',
      role: 'Spare key & pet pickup helper',
      phone: '+91 98765 00000',
      availability: 'Call / SMS',
      category: ContactCategory.family,
      notes: 'Replace with a real family member or neighbor near your home.',
    ),
  ];
}
