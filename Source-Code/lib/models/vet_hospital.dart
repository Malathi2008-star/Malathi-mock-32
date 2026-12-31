class VetHospital {
  const VetHospital({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.hours,
    required this.isOpen24Hours,
    this.services = const <String>[],
    this.notes = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final String hours;
  final bool isOpen24Hours;
  final List<String> services;
  final String notes;
  final bool isCustom;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'hours': hours,
      'isOpen24Hours': isOpen24Hours,
      'services': services,
      'notes': notes,
      'isCustom': isCustom,
    };
  }

  factory VetHospital.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'] as List<dynamic>?;
    return VetHospital(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      hours: json['hours'] as String? ?? '',
      isOpen24Hours: json['isOpen24Hours'] as bool? ?? false,
      services: rawServices?.whereType<String>().toList() ?? const <String>[],
      notes: json['notes'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

abstract final class VetDirectoryDefaults {
  /// Clearly marked sample clinics so users can preview the directory offline
  /// and add their own verified local veterinary hospitals.
  static const List<VetHospital> sampleHospitals = [
    VetHospital(
      id: 'sample_city_emergency',
      name: 'City Paws 24/7 Emergency Hospital (Sample)',
      address: '42 Greenways Avenue, Central District',
      phone: '+91 422 200 1122',
      hours: 'Open 24 hours, 7 days',
      isOpen24Hours: true,
      services: ['Emergency ICU', 'Oxygen Therapy', 'X-Ray', 'Surgery'],
      notes: 'Sample listing — replace or add your verified local emergency vet.',
    ),
    VetHospital(
      id: 'sample_companion_care',
      name: 'Companion Care Multi-Specialty Vet (Sample)',
      address: '118 Lakeview Road, West Park',
      phone: '+91 422 200 3344',
      hours: 'Mon-Sun, 8:00 AM - 10:00 PM',
      isOpen24Hours: false,
      services: ['Vaccinations', 'Diagnostics', 'Dental Care', 'Grooming'],
      notes: 'Appointments recommended for routine boosters and checkups.',
    ),
    VetHospital(
      id: 'sample_harbor_animal',
      name: 'Harbor Trauma & Critical Care Center (Sample)',
      address: '7 Bypass Junction, South Medical Zone',
      phone: '+91 422 200 5566',
      hours: 'Open 24 hours, 7 days',
      isOpen24Hours: true,
      services: ['Emergency ICU', 'Poison Control', 'Blood Bank', 'Surgery'],
      notes: 'Call ahead during storms or power outages to confirm triage desk.',
    ),
    VetHospital(
      id: 'sample_avian_exotic',
      name: 'Feather & Whiskers Small-Pet Clinic (Sample)',
      address: '19 Garden Lane, North Colony',
      phone: '+91 422 200 7788',
      hours: 'Mon-Sat, 9:30 AM - 7:30 PM',
      isOpen24Hours: false,
      services: ['Birds & Exotics', 'Rabbits', 'Vaccinations', 'Checkups'],
      notes: 'Specialized quiet exam rooms for cats, birds, and rabbits.',
    ),
  ];
}
