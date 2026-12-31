enum LearningDifficulty {
  beginner('Beginner'),
  essential('Essential'),
  advanced('Advanced');

  const LearningDifficulty(this.label);

  final String label;
}

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.title,
    required this.content,
    required this.keyTakeaway,
  });

  final String id;
  final String title;
  final String content;
  final String keyTakeaway;
}

class LearningQuizQuestion {
  const LearningQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class LearningModule {
  const LearningModule({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.difficulty,
    required this.durationLabel,
    required this.lessons,
    required this.quiz,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final LearningDifficulty difficulty;
  final String durationLabel;
  final List<LearningLesson> lessons;
  final List<LearningQuizQuestion> quiz;

  int completedLessonsCount(Set<String> completedLessonIds) {
    return lessons
        .where((lesson) => completedLessonIds.contains(lesson.id))
        .length;
  }

  bool isCompleted(Set<String> completedLessonIds) {
    return lessons.isNotEmpty &&
        completedLessonsCount(completedLessonIds) == lessons.length;
  }

  double progressFor(Set<String> completedLessonIds) {
    if (lessons.isEmpty) {
      return 0.0;
    }
    return completedLessonsCount(completedLessonIds) / lessons.length;
  }
}

abstract final class PetSafetyLearningContent {
  static const List<LearningModule> modules = [
    LearningModule(
      id: 'mod_first_aid',
      title: 'Pet First-Aid Basics',
      summary: 'Calm assessment, safe handling, and basic wound care before reaching the vet.',
      category: 'First Aid',
      difficulty: LearningDifficulty.beginner,
      durationLabel: '6 min',
      lessons: [
        LearningLesson(
          id: 'les_fa_1',
          title: 'Stay Calm & Assess Safely',
          content:
              'Injured or frightened pets may bite even trusted owners. Speak softly, approach slowly from the side, and check breathing and responsiveness before moving them.',
          keyTakeaway:
              'Protect yourself first and keep the environment quiet to lower your pet\'s stress.',
        ),
        LearningLesson(
          id: 'les_fa_2',
          title: 'Control Minor Bleeding',
          content:
              'Place clean sterile gauze over the wound and hold firm, gentle pressure for 3 to 5 minutes. Avoid lifting the pad early to peek—add more gauze on top if it soaks through.',
          keyTakeaway:
              'Steady pressure with clean gauze helps clots form safely until vet evaluation.',
        ),
        LearningLesson(
          id: 'les_fa_3',
          title: 'Know What Belongs in Your Kit',
          content:
              'Keep non-stick bandages, saline wound wash, blunt-tip scissors, disposable gloves, and a digital thermometer in a labeled waterproof pouch.',
          keyTakeaway:
              'Check and restock pet first-aid supplies every 3 to 6 months.',
        ),
      ],
      quiz: [
        LearningQuizQuestion(
          id: 'q_fa_1',
          question: 'How long should you hold steady pressure on a minor bleeding wound?',
          options: [
            '10 seconds',
            '3 to 5 minutes',
            '30 minutes',
          ],
          correctIndex: 1,
          explanation:
              'Holding gentle, uninterrupted pressure for 3 to 5 minutes gives the blood time to clot.',
        ),
        LearningQuizQuestion(
          id: 'q_fa_2',
          question: 'Why should you approach an injured pet slowly and speak softly?',
          options: [
            'To make them bark loudly',
            'Because even gentle pets may bite when scared or in pain',
            'To speed up their heart rate',
          ],
          correctIndex: 1,
          explanation:
              'Pain and panic can trigger defensive bites, so calm handling protects both you and your pet.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod_heatstroke',
      title: 'Heatstroke & Hydration Safety',
      summary: 'Prevent hot-pavement burns, recognize overheating early, and cool pets safely.',
      category: 'Weather Safety',
      difficulty: LearningDifficulty.essential,
      durationLabel: '5 min',
      lessons: [
        LearningLesson(
          id: 'les_hs_1',
          title: 'The 5-Second Pavement Test',
          content:
              'Asphalt and concrete absorb heat quickly and can blister paw pads. Press the back of your hand against the ground for 5 seconds—if it feels too hot for you, it is too hot for your pet.',
          keyTakeaway:
              'Schedule dog walks early in the morning or after sunset during warm weather.',
        ),
        LearningLesson(
          id: 'les_hs_2',
          title: 'Early Signs of Overheating',
          content:
              'Watch for frantic panting, thick drooling, bright red or pale gums, stumbling, vomiting, or sudden collapse—especially in flat-faced, senior, or thick-coated pets.',
          keyTakeaway:
              'Acting at the first signs of heavy panting prevents rapid organ stress.',
        ),
        LearningLesson(
          id: 'les_hs_3',
          title: 'Safe Cooling Steps',
          content:
              'Move immediately into shade or air conditioning, apply cool (never ice-cold) damp towels to paws, belly, and neck, offer small sips of cool water if alert, and call your vet.',
          keyTakeaway:
              'Never use ice baths—rapid freezing constricts blood vessels and traps core heat.',
        ),
      ],
      quiz: [
        LearningQuizQuestion(
          id: 'q_hs_1',
          question: 'What water temperature should you use to cool an overheated pet?',
          options: [
            'Ice-cold water bath',
            'Cool (not ice-cold) water and damp towels',
            'Hot water to open pores',
          ],
          correctIndex: 1,
          explanation:
              'Cool water lowers temperature steadily without causing shock or constricting blood vessels.',
        ),
        LearningQuizQuestion(
          id: 'q_hs_2',
          question: 'How long should you press the back of your hand on pavement to test heat?',
          options: [
            '1 second',
            '5 seconds',
            '30 seconds',
          ],
          correctIndex: 1,
          explanation:
              'If the surface is uncomfortably hot for your hand for 5 seconds, it can burn paw pads.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod_toxins',
      title: 'Household Toxins & Poison Prevention',
      summary: 'Spot common foods, plants, and cleaners that pose serious risks to pets.',
      category: 'Home Safety',
      difficulty: LearningDifficulty.essential,
      durationLabel: '7 min',
      lessons: [
        LearningLesson(
          id: 'les_tx_1',
          title: 'Dangerous Foods to Keep Out of Reach',
          content:
              'Chocolate, grapes, raisins, onions, garlic, macadamia nuts, and xylitol (found in sugar-free gum and some peanut butters) can be toxic even in small amounts.',
          keyTakeaway:
              'Store human snacks and trash inside latched cabinets or high closed shelves.',
        ),
        LearningLesson(
          id: 'les_tx_2',
          title: 'Hidden Plant & Chemical Hazards',
          content:
              'Lilies are severely toxic to cats (even pollen or vase water). Floor cleaners, antifreeze, rodent bait, and human pain relievers should always stay sealed away.',
          keyTakeaway:
              'Check pet-toxicity before bringing new houseplants or garden sprays home.',
        ),
        LearningLesson(
          id: 'les_tx_3',
          title: 'What to Do After Suspected Ingestion',
          content:
              'Remove the remaining item safely, note the approximate amount and time eaten, keep the packaging or plant photo, and contact an emergency vet right away.',
          keyTakeaway:
              'Do not induce vomiting unless a veterinarian explicitly instructs you to.',
        ),
      ],
      quiz: [
        LearningQuizQuestion(
          id: 'q_tx_1',
          question: 'Which flower is extremely dangerous to cats even from its pollen or vase water?',
          options: [
            'True lilies',
            'Marigolds',
            'Sunflowers',
          ],
          correctIndex: 0,
          explanation:
              'True lilies can cause acute kidney failure in cats from tiny exposures.',
        ),
        LearningQuizQuestion(
          id: 'q_tx_2',
          question: 'What should you do if you think your pet swallowed a toxin?',
          options: [
            'Give milk and wait until tomorrow',
            'Induce vomiting immediately without asking',
            'Save the packaging, note the time/amount, and call a vet immediately',
          ],
          correctIndex: 2,
          explanation:
              'Some substances cause more harm coming back up; always follow veterinarian guidance.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod_evacuation',
      title: 'Emergency Evacuation & Go-Bag Mastery',
      summary: 'Build a grab-and-go kit and practice stress-free carrier exits for every pet.',
      category: 'Disaster Prep',
      difficulty: LearningDifficulty.essential,
      durationLabel: '6 min',
      lessons: [
        LearningLesson(
          id: 'les_ev_1',
          title: 'Pack a 7-Day Pet Go-Bag',
          content:
              'Include 7 days of sealed food, bottled water, collapsible bowls, waste bags, spare leash/harness, 2 weeks of backup medications, and a comfort blanket.',
          keyTakeaway:
              'Keep the go-bag right beside your carriers near the main exit door.',
        ),
        LearningLesson(
          id: 'les_ev_2',
          title: 'Train Fast Carrier Comfort',
          content:
              'Leave carriers open at home with a soft towel and occasional treats inside so pets view them as safe dens rather than scary vet boxes during an emergency.',
          keyTakeaway:
              'Regular 5-minute treat practice dramatically cuts evacuation loading time.',
        ),
        LearningLesson(
          id: 'les_ev_3',
          title: 'Keep IDs & Documents Waterproof',
          content:
              'Place printed vaccination cards, microchip IDs, a clear recent photo of you with each pet, and your vet phone list inside a sealed waterproof sleeve.',
          keyTakeaway:
              'Backup paper records work even when cell towers or batteries fail.',
        ),
      ],
      quiz: [
        LearningQuizQuestion(
          id: 'q_ev_1',
          question: 'Why should you keep carriers out and open at home with treats inside?',
          options: [
            'So pets feel comfortable entering quickly during an emergency',
            'To take up extra hallway space',
            'So pets avoid the carrier permanently',
          ],
          correctIndex: 0,
          explanation:
              'Positive daily association makes it far easier to secure pets calmly under pressure.',
        ),
        LearningQuizQuestion(
          id: 'q_ev_2',
          question: 'How many days of food and water are recommended in a pet go-bag?',
          options: [
            '1 day',
            '7 days',
            '1 hour',
          ],
          correctIndex: 1,
          explanation:
              'A 7-day sealed supply bridges shelter stays, supply shortages, and travel delays.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod_recovery',
      title: 'Post-Disaster Health & Recovery Care',
      summary: 'Safely inspect your home, rinse contaminants, and monitor delayed illness signs.',
      category: 'Recovery',
      difficulty: LearningDifficulty.advanced,
      durationLabel: '8 min',
      lessons: [
        LearningLesson(
          id: 'les_rc_1',
          title: 'Inspect for Hidden Home Hazards',
          content:
              'Before releasing pets indoors or into a yard, check for broken glass, nails, downed power lines, gas odors, damaged fences, and displaced wildlife.',
          keyTakeaway:
              'Keep dogs leashed outdoors even in familiar fenced yards after storms or quakes.',
        ),
        LearningLesson(
          id: 'les_rc_2',
          title: 'Decontaminate Paws & Coat',
          content:
              'After floodwater, soot, or drywall dust exposure, rinse paws and coat with clean lukewarm water and mild pet-safe shampoo. Dry thoroughly between toes and ears.',
          keyTakeaway:
              'Washing promptly prevents skin infections and stops pets from licking off toxins.',
        ),
        LearningLesson(
          id: 'les_rc_3',
          title: 'Monitor for 7 Days After Exposure',
          content:
              'Watch closely for coughing, vomiting, diarrhea, fever, eye redness, limping, or sudden lethargy. Some smoke and waterborne illnesses appear days later.',
          keyTakeaway:
              'Early vet check-ins catch delayed respiratory or stomach infections fast.',
        ),
      ],
      quiz: [
        LearningQuizQuestion(
          id: 'q_rc_1',
          question: 'Why should dogs stay on a leash in their own yard right after a flood or quake?',
          options: [
            'Because scents change, fences may be broken, and debris may hide hazards',
            'Because dogs forget how to walk',
            'Only to make photos look neat',
          ],
          correctIndex: 0,
          explanation:
              'Post-disaster stress, unfamiliar scents, and hidden debris greatly raise escape and injury risks.',
        ),
        LearningQuizQuestion(
          id: 'q_rc_2',
          question: 'How long should you monitor a pet for delayed symptoms after smoke or flood exposure?',
          options: [
            'Only 10 minutes',
            'Up to 7 days',
            'No monitoring is needed if they look happy',
          ],
          correctIndex: 1,
          explanation:
              'Respiratory irritation and waterborne infections can take days to become noticeable.',
        ),
      ],
    ),
  ];
}
