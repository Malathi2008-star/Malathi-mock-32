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

enum GuideCategory {
  firstAid('First Aid'),
  disasterPrep('Disaster Prep'),
  emergencyKit('Go-Bag Kit'),
  evacuation('Evacuation');

  const GuideCategory(this.label);

  final String label;
}

class PrepChecklistItem {
  const PrepChecklistItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.category,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String detail;
  final GuideCategory category;
  final bool isCustom;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'detail': detail,
      'category': category.name,
      'isCustom': isCustom,
    };
  }

  factory PrepChecklistItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final category = GuideCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => GuideCategory.emergencyKit,
    );
    return PrepChecklistItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      category: category,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

class EmergencyGuide {
  const EmergencyGuide({
    required this.id,
    required this.title,
    required this.summary,
    required this.severity,
    required this.responseTime,
    required this.steps,
    required this.avoid,
    this.category = GuideCategory.firstAid,
    this.prepItems = const <String>[],
  });

  final String id;
  final String title;
  final String summary;
  final AlertSeverity severity;
  final String responseTime;
  final List<String> steps;
  final List<String> avoid;
  final GuideCategory category;
  final List<String> prepItems;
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
    EmergencyGuide(
      id: 'prep_gobag',
      title: 'Pet Emergency Go-Bag Kit',
      summary: 'Pack 7 days of essentials so you can leave safely in minutes.',
      severity: AlertSeverity.info,
      responseTime: 'Prepare ahead',
      category: GuideCategory.emergencyKit,
      steps: [
        'Store a dedicated waterproof bag or tote near your main exit door.',
        'Pack 7 days of pet food in airtight pouches plus bottled drinking water.',
        'Include printed vaccination cards, recent pet photo, and microchip number.',
        'Check expiry dates on food, water, and medications every 3 months.',
      ],
      avoid: [
        'Do not pack open food bags that can spoil or attract pests.',
        'Do not leave your pet carrier buried inside a locked storage room.',
      ],
      prepItems: [
        '7-day food & bottled water supply',
        'Collapsible bowls and spare leash/harness',
        'Printed vet & vaccination records',
        '2-week backup prescription medications',
        'Pet first-aid gauze, tape, and saline wipes',
      ],
    ),
    EmergencyGuide(
      id: 'prep_storm_flood',
      title: 'Storm, Flood & Cyclone Prep',
      summary: 'Protect frightened pets during severe weather and rising water.',
      severity: AlertSeverity.moderate,
      responseTime: 'Before landfall',
      category: GuideCategory.disasterPrep,
      steps: [
        'Bring all outdoor pets inside well before heavy rain or strong winds begin.',
        'Verify collars fit snugly with updated phone number and ID tags.',
        'Keep carriers ready on an upper floor or elevated dry area.',
        'Set up a calm interior room away from windows with familiar bedding.',
      ],
      avoid: [
        'Do not tether or leave pets unattended outside during storms.',
        'Do not let pets drink floodwater, which may carry bacteria or chemicals.',
      ],
      prepItems: [
        'Sturdy carrier placed on high ground',
        'Absorbent drying towels and puppy pads',
        'Waterproof pouch for health documents',
      ],
    ),
    EmergencyGuide(
      id: 'prep_fire_evac',
      title: 'Home Fire & Evacuation Plan',
      summary: 'Practice fast, calm exits and alert responders to pets indoors.',
      severity: AlertSeverity.high,
      responseTime: 'Plan & drill',
      category: GuideCategory.evacuation,
      steps: [
        'Place a pet-rescue sticker near your front door listing how many pets live inside.',
        'Keep leashes and carriers in the same predictable spot for smoke or dark exits.',
        'Practice calling pets into their carrier quickly using high-value treats.',
        'Arrange a trusted neighbor who can evacuate your pets if you are away.',
      ],
      avoid: [
        'Do not delay your own escape to search for a hiding pet during active fire.',
        'Do not forget to update your pet count on door stickers after adopting.',
      ],
      prepItems: [
        'Front-door pet rescue decal',
        'Carrier & leash stored by main exit',
        'Trusted neighbor backup contact',
      ],
    ),
    EmergencyGuide(
      id: 'prep_power_heat',
      title: 'Power Outage & Heatwave Prep',
      summary: 'Keep pets cool, hydrated, and safe when electricity goes out.',
      severity: AlertSeverity.moderate,
      responseTime: 'Seasonal prep',
      category: GuideCategory.disasterPrep,
      steps: [
        'Freeze spare water bottles ahead of summer outages to cool rooms and drinking water.',
        'Keep a battery-powered fan and cooling mat ready for thick-coated pets.',
        'Prepare an insulated cooler bag if your pet relies on refrigerated medicine.',
        'Shade indoor cages and aquariums away from direct afternoon sunlight.',
      ],
      avoid: [
        'Do not leave pets inside parked vehicles even with windows cracked.',
        'Do not use burning candles where curious tails or paws can reach.',
      ],
      prepItems: [
        'Frozen backup water jugs',
        'Battery fan and cooling towel/mat',
        'Insulated pouch for cold medications',
      ],
    ),
  ];

  static const List<PrepChecklistItem> readinessChecklist = [
    PrepChecklistItem(
      id: 'prep_item_food_water',
      title: '7-day food & bottled water',
      detail: 'Sealed dry/wet food plus clean drinking water for each pet.',
      category: GuideCategory.emergencyKit,
    ),
    PrepChecklistItem(
      id: 'prep_item_carrier',
      title: 'Sturdy carrier & spare leash',
      detail: 'Labeled with your phone number and stored near the exit.',
      category: GuideCategory.evacuation,
    ),
    PrepChecklistItem(
      id: 'prep_item_records',
      title: 'Vaccination & microchip copies',
      detail: 'Waterproof folder with vet booklet, ID photo, and chip number.',
      category: GuideCategory.emergencyKit,
    ),
    PrepChecklistItem(
      id: 'prep_item_meds',
      title: 'Backup medications (2 weeks)',
      detail: 'Include dosing schedule and prescribing clinic contact.',
      category: GuideCategory.emergencyKit,
    ),
    PrepChecklistItem(
      id: 'prep_item_first_aid',
      title: 'Pet first-aid supplies',
      detail: 'Sterile gauze, non-stick tape, saline rinse, and blunt scissors.',
      category: GuideCategory.firstAid,
    ),
    PrepChecklistItem(
      id: 'prep_item_vet_contacts',
      title: '24/7 vet & poison hotline card',
      detail: 'Printed emergency clinic address and backup neighbor number.',
      category: GuideCategory.evacuation,
    ),
    PrepChecklistItem(
      id: 'prep_item_id_tags',
      title: 'Updated collar & ID tag check',
      detail: 'Confirm tag engraving is readable and collar fits securely.',
      category: GuideCategory.disasterPrep,
    ),
    PrepChecklistItem(
      id: 'prep_item_comfort',
      title: 'Comfort blanket, towels & waste bags',
      detail: 'Familiar scent reduces stress in shelters or during travel.',
      category: GuideCategory.disasterPrep,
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
