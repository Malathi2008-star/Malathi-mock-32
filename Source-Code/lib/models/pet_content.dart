enum PetSpecies {
  dog('Dog'),
  cat('Cat'),
  bird('Bird'),
  rabbit('Rabbit'),
  other('Other');

  const PetSpecies(this.label);

  final String label;

  static PetSpecies fromName(String? value) {
    for (final species in PetSpecies.values) {
      if (species.name == value) {
        return species;
      }
    }
    return PetSpecies.other;
  }
}

enum PetGender {
  male('Male'),
  female('Female'),
  unknown('Not specified');

  const PetGender(this.label);

  final String label;

  static PetGender fromName(String? value) {
    for (final gender in PetGender.values) {
      if (gender.name == value) {
        return gender;
      }
    }
    return PetGender.unknown;
  }
}

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.ageLabel,
    required this.weightKg,
    required this.isVaccinated,
    this.gender = PetGender.unknown,
    this.color = '',
    this.microchipId = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final PetSpecies species;
  final String breed;
  final String ageLabel;
  final double weightKg;
  final bool isVaccinated;
  final PetGender gender;
  final String color;
  final String microchipId;
  final String notes;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species.name,
      'breed': breed,
      'ageLabel': ageLabel,
      'weightKg': weightKg,
      'isVaccinated': isVaccinated,
      'gender': gender.name,
      'color': color,
      'microchipId': microchipId,
      'notes': notes,
    };
  }

  factory PetProfile.fromJson(Map<String, dynamic> json) {
    return PetProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      species: PetSpecies.fromName(json['species'] as String?),
      breed: json['breed'] as String? ?? 'Mixed breed',
      ageLabel: json['ageLabel'] as String? ?? '1 yr',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
      isVaccinated: json['isVaccinated'] as bool? ?? false,
      gender: PetGender.fromName(json['gender'] as String?),
      color: json['color'] as String? ?? '',
      microchipId: json['microchipId'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }
}

enum AlertSeverity { high, moderate, info }

class EmergencyGuide {
  const EmergencyGuide({
    required this.id,
    required this.title,
    required this.summary,
    required this.severity,
    required this.responseTime,
    required this.steps,
    required this.avoid,
  });

  final String id;
  final String title;
  final String summary;
  final AlertSeverity severity;
  final String responseTime;
  final List<String> steps;
  final List<String> avoid;
}

class SafetyUpdate {
  const SafetyUpdate({
    required this.id,
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.summary,
    required this.recommendation,
    required this.severity,
  });

  final String id;
  final String title;
  final String category;
  final String dateLabel;
  final String summary;
  final String recommendation;
  final AlertSeverity severity;
}

abstract final class PetReadyContent {
  static const List<EmergencyGuide> emergencyGuides = [
    EmergencyGuide(
      id: 'guide_heatstroke',
      title: 'Heatstroke',
      summary: 'Rapid panting, drooling, bright red gums, or sudden weakness.',
      severity: AlertSeverity.high,
      responseTime: 'Act immediately',
      steps: [
        'Move your pet into shade or an air-conditioned room right away.',
        'Place cool (not ice-cold) damp towels on the paws, belly, and neck.',
        'Offer small sips of fresh cool water if your pet is alert.',
        'Call your veterinarian immediately even if breathing improves.',
      ],
      avoid: [
        'Do not use ice water or ice baths, which can cause shock.',
        'Do not force water into the mouth of a drowsy pet.',
      ],
    ),
    EmergencyGuide(
      id: 'guide_toxin',
      title: 'Possible Poisoning',
      summary: 'Chocolate, grapes, xylitol, lilies, or household cleaners.',
      severity: AlertSeverity.high,
      responseTime: 'Call vet now',
      steps: [
        'Remove any remaining substance safely away from your pet.',
        'Note what was eaten, roughly how much, and the exact time.',
        'Keep the product packaging or plant photo for your veterinarian.',
        'Head to an emergency clinic as advised by the vet team.',
      ],
      avoid: [
        'Do not induce vomiting unless a veterinarian explicitly instructs it.',
        'Do not give milk or home remedies.',
      ],
    ),
    EmergencyGuide(
      id: 'guide_choking',
      title: 'Choking & Airway',
      summary: 'Pawing at the mouth, gagging, or trouble drawing breath.',
      severity: AlertSeverity.high,
      responseTime: 'Act within seconds',
      steps: [
        'Stay calm and gently open the mouth only if the object is clearly visible.',
        'Carefully sweep out a loose object without pushing it deeper.',
        'If breathing stops or distress continues, rush to the nearest vet clinic.',
      ],
      avoid: [
        'Do not reach blindly into the throat.',
        'Do not risk a bite from a panicked pet without safe restraint.',
      ],
    ),
    EmergencyGuide(
      id: 'guide_wound',
      title: 'Cuts & Bleeding',
      summary: 'Active bleeding from paws, ears, or minor outdoor scrapes.',
      severity: AlertSeverity.moderate,
      responseTime: 'Stabilize first',
      steps: [
        'Apply steady, gentle pressure with clean sterile gauze for 3-5 minutes.',
        'Rinse minor scrapes gently with clean lukewarm water once bleeding slows.',
        'Keep your pet calm and prevent licking with a soft bandage or collar.',
        'See a vet for deep cuts, puncture wounds, or bleeding lasting over 10 minutes.',
      ],
      avoid: [
        'Do not apply harsh disinfectants like hydrogen peroxide deep into wounds.',
        'Do not wrap bandages so tightly that circulation is restricted.',
      ],
    ),
  ];

  static const List<SafetyUpdate> safetyUpdates = [
    SafetyUpdate(
      id: 'update_heat',
      title: 'Midday Pavement Heat Advisory',
      category: 'Weather',
      dateLabel: 'Today',
      summary: 'Warm afternoon surfaces can burn paw pads within minutes.',
      recommendation:
          'Walk dogs before 9:00 AM or after 6:00 PM and test asphalt with the back of your hand for 5 seconds.',
      severity: AlertSeverity.high,
    ),
    SafetyUpdate(
      id: 'update_ticks',
      title: 'Seasonal Tick & Flea Alert',
      category: 'Health',
      dateLabel: 'This week',
      summary: 'Humid weather increases tick activity in parks and grassy trails.',
      recommendation:
          'Check ears, collar area, and between toes after every outdoor walk and keep monthly preventives active.',
      severity: AlertSeverity.moderate,
    ),
    SafetyUpdate(
      id: 'update_vaccines',
      title: 'Annual Vaccination Check-in',
      category: 'Wellness',
      dateLabel: 'Reminder',
      summary: 'Up-to-date boosters protect pets during boarding and group walks.',
      recommendation:
          'Review rabies, DHPP, and feline core booster dates in your vet booklet ahead of travel.',
      severity: AlertSeverity.info,
    ),
    SafetyUpdate(
      id: 'update_hydration',
      title: 'Clean Water & Bowl Hygiene',
      category: 'Daily Care',
      dateLabel: 'Tip',
      summary: 'Standing water bowls collect bacteria faster in warm weather.',
      recommendation:
          'Wash water bowls daily with mild soap and refresh drinking water at least twice a day.',
      severity: AlertSeverity.info,
    ),
  ];
}
