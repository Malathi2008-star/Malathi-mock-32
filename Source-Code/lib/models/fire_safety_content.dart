enum FirePhase {
  before('Before'),
  during('During'),
  after('After');

  const FirePhase(this.label);

  final String label;
}

class FireSafetyPhaseGuide {
  const FireSafetyPhaseGuide({
    required this.phase,
    required this.headline,
    required this.summary,
    required this.doSteps,
    required this.avoidSteps,
  });

  final FirePhase phase;
  final String headline;
  final String summary;
  final List<String> doSteps;
  final List<String> avoidSteps;
}

class FirePreventionTip {
  const FirePreventionTip({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

abstract final class FireSafetyContent {
  static const List<FireSafetyPhaseGuide> phaseGuides = [
    FireSafetyPhaseGuide(
      phase: FirePhase.before,
      headline: 'Plan exits & prevent home fires',
      summary: 'Simple habits and decals give pets the best chance to escape safely.',
      doSteps: [
        'Place a pet-rescue sticker on your front window or door listing how many pets live inside.',
        'Store collars, leashes, and carriers in the same easy-to-reach spot near your main exit.',
        'Install interconnected smoke alarms and practice calling pets into carriers using treats.',
        'Keep a spare key and evacuation plan with a trusted neighbor who can help if you are away.',
        'Update microchip contact details and keep ID tags fastened securely on collars.',
      ],
      avoidSteps: [
        'Do not keep carriers buried in attics, basements, or locked closets.',
        'Do not leave open flames, candles, or hot appliances unattended near curious pets.',
      ],
    ),
    FireSafetyPhaseGuide(
      phase: FirePhase.during,
      headline: 'Stay low, act fast & alert responders',
      summary: 'Smoke spreads faster than flames—keep people and pets out of danger immediately.',
      doSteps: [
        'If your pet is right beside you, attach a leash or place them in a carrier and exit immediately.',
        'Stay low beneath heavy smoke as you move toward the nearest safe door or stairwell.',
        'Tell arriving firefighters immediately how many pets remain inside and where they usually hide.',
        'Once outside, keep pets securely leashed or crated upwind away from smoke, traffic, and fire trucks.',
        'Drape a light damp breathable cloth briefly over bird or small-pet travel cages to filter floating ash.',
      ],
      avoidSteps: [
        'Never delay your own escape or run back inside a burning building to search for a hiding pet.',
        'Never release terrified dogs or cats off-leash near busy streets during an evacuation.',
      ],
    ),
    FireSafetyPhaseGuide(
      phase: FirePhase.after,
      headline: 'Check for smoke, burns & soot',
      summary: 'Pets can suffer delayed smoke-inhalation effects even when they look alert.',
      doSteps: [
        'Have a veterinarian examine any pet exposed to heavy smoke, heat, or flames—even without visible burns.',
        'Rinse paws, nose, and coat gently with clean cool water if dusted with soot or ash.',
        'Offer fresh clean drinking water and keep your pet resting in a quiet, well-ventilated space.',
        'Wait for fire officials to declare your home safe before bringing pets back indoors.',
        'Inspect floors for broken glass, melted plastics, exposed wiring, and ash before allowing free roaming.',
      ],
      avoidSteps: [
        'Do not apply butter, ointments, or home remedies to suspected burns—use a cool damp cloth only while going to the vet.',
        'Do not ignore coughing, wheezing, or unusual drowsiness up to 48 hours after smoke exposure.',
      ],
    ),
  ];

  static const List<FirePreventionTip> preventionTips = [
    FirePreventionTip(
      title: 'Stove knob covers',
      detail: 'Install child-proof knob covers—jumping dogs and curious cats accidentally ignite burners every year.',
    ),
    FirePreventionTip(
      title: 'Flameless LED candles',
      detail: 'Swap open-flame candles and incense for battery LED lights to prevent tail-swish fires.',
    ),
    FirePreventionTip(
      title: 'Cord & outlet protection',
      detail: 'Bundle electrical cords inside chew-proof sleeves, especially for puppies, kittens, and rabbits.',
    ),
    FirePreventionTip(
      title: 'Fireplace & heater screens',
      detail: 'Keep sturdy mesh guards in front of fireplaces and space heaters, and turn heaters off when leaving home.',
    ),
  ];

  static const List<String> emergencyWarningSigns = [
    'Coughing, wheezing, raspy breathing, or open-mouth breathing (cats) after smoke exposure.',
    'Soot around the nostrils or mouth, red watery eyes, or singed whiskers and fur.',
    'Blistered, swollen, dark, or tender skin patches indicating thermal burns.',
    'Sudden weakness, confusion, pale gums, or collapse (possible carbon monoxide exposure).',
  ];
}
