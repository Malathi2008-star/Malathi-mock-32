enum FloodPhase {
  before('Before'),
  during('During'),
  after('After');

  const FloodPhase(this.label);

  final String label;
}

class FloodSafetyPhaseGuide {
  const FloodSafetyPhaseGuide({
    required this.phase,
    required this.headline,
    required this.summary,
    required this.doSteps,
    required this.avoidSteps,
  });

  final FloodPhase phase;
  final String headline;
  final String summary;
  final List<String> doSteps;
  final List<String> avoidSteps;
}

class SpeciesFloodGuidance {
  const SpeciesFloodGuidance({
    required this.title,
    required this.tips,
  });

  final String title;
  final List<String> tips;
}

abstract final class FloodSafetyContent {
  static const List<FloodSafetyPhaseGuide> phaseGuides = [
    FloodSafetyPhaseGuide(
      phase: FloodPhase.before,
      headline: 'Prepare before water rises',
      summary: 'Act on early weather alerts so pets are safe indoors and ready to move.',
      doSteps: [
        'Bring all outdoor pets indoors as soon as a flood watch or heavy rain alert is issued.',
        'Check collar fit, legible ID tags, and keep your microchip contact number updated.',
        'Seal 7 days of food, bottled water, and backup medications in waterproof pouches.',
        'Move pet carriers, leashes, and vaccination copies onto an upper floor or elevated shelf.',
        'Identify a pet-friendly shelter, hotel, or relative home on higher ground ahead of time.',
      ],
      avoidSteps: [
        'Do not wait until streets are already flooded before loading carriers.',
        'Do not leave food bowls or cages in basements, garages, or low yards.',
      ],
    ),
    FloodSafetyPhaseGuide(
      phase: FloodPhase.during,
      headline: 'Stay dry, elevated & calm',
      summary: 'Keep pets contained away from moving water, broken glass, and electrical hazards.',
      doSteps: [
        'Move family and pets to the highest dry floor or evacuate immediately when advised.',
        'Keep dogs on a secure leash and cats or small pets inside sturdy carriers with dry towels.',
        'Play soft familiar sounds and offer comfort blankets to reduce thunder and water panic.',
        'Use fresh bottled water for drinking and monitor breathing closely if humidity rises.',
        'Take every pet with you during evacuation—never assume they can wait until you return.',
      ],
      avoidSteps: [
        'Never tether or tie pets outdoors during rising water or severe storms.',
        'Never let pets walk, swim, or wade through standing or moving floodwater.',
        'Keep pets away from wet electrical outlets, submerged appliances, and open drains.',
      ],
    ),
    FloodSafetyPhaseGuide(
      phase: FloodPhase.after,
      headline: 'Inspect, rinse & monitor health',
      summary: 'Hidden post-flood hazards remain even after water recedes.',
      doSteps: [
        'Inspect yards and walkways for downed power lines, sharp debris, nails, and snakes before outdoor breaks.',
        'Rinse paws and coat thoroughly with clean lukewarm water and mild pet soap, then dry completely.',
        'Keep dogs on a leash even in familiar fenced yards—scents change and fences may be damaged.',
        'Sanitize bowls, toys, and bedding that touched floodwater or throw away porous soaked items.',
        'Monitor for 7 days for coughing, vomiting, diarrhea, lethargy, or irritated skin sores.',
      ],
      avoidSteps: [
        'Do not allow pets to drink from puddles, mud, or standing floodwater.',
        'Do not return to flood-damaged rooms until utilities and flooring are declared safe.',
      ],
    ),
  ];

  static const List<SpeciesFloodGuidance> speciesGuidance = [
    SpeciesFloodGuidance(
      title: 'Dogs',
      tips: [
        'Use a well-fitted harness rather than a loose collar during slick outdoor exits.',
        'Avoid letting dogs chase debris or frogs near flood edges—watch for hidden currents.',
        'Towel-dry between paw pads and inside floppy ears to prevent fungal infections.',
      ],
    ),
    SpeciesFloodGuidance(
      title: 'Cats',
      tips: [
        'Close off hiding spots under beds and in cabinets early before storms peak.',
        'Line carriers with an absorbent pad and spray or drape a familiar-smelling towel over top.',
        'Pack a compact tray with litter and scoop bags so indoor cats have a safe relief spot.',
      ],
    ),
    SpeciesFloodGuidance(
      title: 'Birds & Small Pets',
      tips: [
        'Place cages on high, stable tables away from drafts and damp windows.',
        'Cover travel cages loosely with a breathable dark cloth during noisy evacuations.',
        'Keep dry bedding, spare hay/pellets, and a small bottle of clean water secured to travel crates.',
      ],
    ),
  ];

  static const List<String> emergencyWarningSigns = [
    'Difficulty breathing, persistent coughing, or choking after water exposure.',
    'Repeated vomiting, bloody diarrhea, fever, or sudden loss of appetite (possible infection or toxin ingestion).',
    'Shivering, pale gums, extreme weakness, or disorientation (hypothermia or shock).',
    'Deep cuts, punctures, limping, or eye redness after contact with debris.',
  ];
}
