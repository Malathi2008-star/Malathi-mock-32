import 'pet_content.dart';

class EmergencyShelter {
  const EmergencyShelter({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.capacity,
    required this.isOpen24Hours,
    this.acceptedSpecies = const <PetSpecies>[],
    this.amenities = const <String>[],
    this.notes = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final String capacity;
  final bool isOpen24Hours;
  final List<PetSpecies> acceptedSpecies;
  final List<String> amenities;
  final String notes;
  final bool isCustom;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'capacity': capacity,
      'isOpen24Hours': isOpen24Hours,
      'acceptedSpecies': acceptedSpecies.map((s) => s.name).toList(),
      'amenities': amenities,
      'notes': notes,
      'isCustom': isCustom,
    };
  }

  factory EmergencyShelter.fromJson(Map<String, dynamic> json) {
    final rawSpecies = json['acceptedSpecies'] as List<dynamic>?;
    final rawAmenities = json['amenities'] as List<dynamic>?;
    return EmergencyShelter(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      capacity: json['capacity'] as String? ?? '',
      isOpen24Hours: json['isOpen24Hours'] as bool? ?? false,
      acceptedSpecies: rawSpecies
              ?.whereType<String>()
              .map(PetSpecies.fromName)
              .toList() ??
          const <PetSpecies>[],
      amenities:
          rawAmenities?.whereType<String>().toList() ?? const <String>[],
      notes: json['notes'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

abstract final class EmergencyShelterDefaults {
  /// Clearly marked sample listings so users can explore the shelter directory
  /// offline and save their own verified local pet-friendly shelters.
  static const List<EmergencyShelter> sampleShelters = [
    EmergencyShelter(
      id: 'sample_safe_paws_hub',
      name: 'SafePaws Community Relief Hub (Sample)',
      address: '88 Civic Center Road, Highground Sector',
      phone: '+91 422 300 1100',
      capacity: '45 pets • Family & pet suites',
      isOpen24Hours: true,
      acceptedSpecies: [PetSpecies.dog, PetSpecies.cat],
      amenities: ['Elevated Floor', 'Backup Generator', 'Vet Triage', 'Crates'],
      notes: 'Sample listing — call ahead during alerts to confirm space.',
    ),
    EmergencyShelter(
      id: 'sample_greenpark_hotel',
      name: 'GreenPark Pet-Friendly Hotel (Sample)',
      address: '15 Airport Bypass, East Zone',
      phone: '+91 422 300 2200',
      capacity: '30 rooms • Up to 2 pets/room',
      isOpen24Hours: true,
      acceptedSpecies: [PetSpecies.dog, PetSpecies.cat, PetSpecies.rabbit],
      amenities: ['A/C Rooms', 'Relief Area', 'Parking', 'Fresh Water'],
      notes: 'Bring vaccination card and leash or carrier at check-in.',
    ),
    EmergencyShelter(
      id: 'sample_whispering_wings',
      name: 'Calm Haven Small-Pet & Avian Boarding (Sample)',
      address: '27 Orchard Lane, North Hill',
      phone: '+91 422 300 3300',
      capacity: '25 cages • Quiet indoor wing',
      isOpen24Hours: false,
      acceptedSpecies: [PetSpecies.cat, PetSpecies.bird, PetSpecies.rabbit],
      amenities: ['Quiet Rooms', 'Temp Control', 'Small Cages', 'Daily Care'],
      notes: 'Intake hours: 7:00 AM - 10:00 PM; 24/7 phone line during storms.',
    ),
    EmergencyShelter(
      id: 'sample_westside_hall',
      name: 'Westside Disaster Relief Grounds (Sample)',
      address: '104 Stadium Link Road, West End',
      phone: '+91 422 300 4400',
      capacity: '60+ pets • Covered kennels',
      isOpen24Hours: true,
      acceptedSpecies: [
        PetSpecies.dog,
        PetSpecies.cat,
        PetSpecies.bird,
        PetSpecies.rabbit,
        PetSpecies.other,
      ],
      amenities: ['All Species', 'Food Bank', 'Water Station', 'Volunteer Help'],
      notes: 'Bring labeled carriers and 3-7 days of pet food if possible.',
    ),
  ];
}
