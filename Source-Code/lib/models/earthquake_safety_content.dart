enum EarthquakePhase {
  before('Before'),
  during('During'),
  after('After');

  const EarthquakePhase(this.label);

  final String label;
}

class EarthquakeSafetyPhaseGuide {
  const EarthquakeSafetyPhaseGuide({
    required this.phase,
    required this.headline,
    required this.summary,
    required this.doSteps,
    required this.avoidSteps,
  });

  final EarthquakePhase phase;
  final String headline;
  final String summary;
  final List<String> doSteps;
  final List<String> avoidSteps;
}

class EarthquakeRoomCheck {
  const EarthquakeRoomCheck({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

abstract final class EarthquakeSafetyContent {
  static const List<EarthquakeSafetyPhaseGuide> phaseGuides = [
    EarthquakeSafetyPhaseGuide(
      phase: EarthquakePhase.before,
      headline: 'Anchor hazards & pick a safe spot',
      summary: 'Most earthquake pet injuries come from falling furniture, glass, and panicked escapes.',
      doSteps: [
        'Choose an interior safe zone away from windows, mirrors, hanging frames, and tall shelves.',
        'Anchor bookshelves, TVs, and storage cabinets to wall studs so they cannot tip onto pet beds.',
        'Keep pet carriers, spare leashes, and sturdy shoes together near your primary exit door.',
        'Use child-proof latches on cabinets holding medications, cleaners, and airtight pet food.',
        'Keep collars with updated ID tags on pets and confirm microchip registration is current.',
      ],
      avoidSteps: [
        'Do not place pet crates, beds, or cages directly beneath heavy wall art or window glass.',
        'Do not keep chemical bottles on high open shelves above feeding areas.',
      ],
    ),
    EarthquakeSafetyPhaseGuide(
      phase: EarthquakePhase.during,
      headline: 'Drop, Cover & Hold On first',
      summary: 'Stay calm and protect yourself first—panicked pets may bite or bolt while the ground shakes.',
      doSteps: [
        'Drop, cover your head and neck under a sturdy table, and hold on until shaking fully stops.',
        'Use a calm, steady voice to reassure pets that are already within arm\'s reach.',
        'Move away from glass doors, hanging lights, aquariums, and brick chimneys if safely possible.',
        'Keep your car pulled over safely with pets buckled or crated if driving when shaking starts.',
      ],
      avoidSteps: [
        'Never run outside or through doorways while strong shaking is still underway.',
        'Do not grab or force a terrified pet into a carrier mid-quake—wait until shaking stops.',
      ],
    ),
    EarthquakeSafetyPhaseGuide(
      phase: EarthquakePhase.after,
      headline: 'Watch for aftershocks & broken debris',
      summary: 'Inspect carefully before letting pets walk freely, and keep them leashed against bolting.',
      doSteps: [
        'Put on sturdy shoes before walking through rooms, and check floors for broken glass and nails.',
        'Keep dogs leashed and cats or small pets inside carriers—aftershocks frequently trigger escapes.',
        'Check for gas smells, downed power lines, water leaks, and cracked masonry before re-entering rooms.',
        'Search calmly under beds and inside closets with a flashlight for quiet or hiding pets.',
        'Inspect paws, mouth, and coat for cuts, dust, or spilled household chemicals; rinse gently if needed.',
      ],
      avoidSteps: [
        'Do not light matches, candles, or stoves if you smell gas or suspect damaged lines.',
        'Do not allow pets to lick fallen debris, spilled cleaners, or standing broken-pipe water.',
      ],
    ),
  ];

  static const List<EarthquakeRoomCheck> roomChecks = [
    EarthquakeRoomCheck(
      title: 'Anchor tall furniture',
      detail: 'Strap bookcases, dressers, and wardrobes to wall studs so they stay upright during tremors.',
    ),
    EarthquakeRoomCheck(
      title: 'Safe sleep & crate zones',
      detail: 'Place dog beds and cat trees away from glass windows, mirrors, and heavy hanging decor.',
    ),
    EarthquakeRoomCheck(
      title: 'Secure cages & tanks',
      detail: 'Latch bird and rabbit cages firmly, and anchor aquarium stands on low non-slip surfaces.',
    ),
    EarthquakeRoomCheck(
      title: 'Latch chemical cabinets',
      detail: 'Install safety latches on cupboards storing cleaners, medicines, and dry food bins.',
    ),
  ];

  static const List<String> emergencyWarningSigns = [
    'Bleeding paws, limping, swelling, or signs of pain after contact with falling items or glass.',
    'Rapid shallow breathing, pale gums, shaking, or collapse indicating injury or shock.',
    'Coughing, choking, or eye irritation from drywall dust, smoke, or debris.',
    'Drooling, vomiting, or lethargy after suspected ingestion of spilled chemicals or broken plastics.',
  ];
}
