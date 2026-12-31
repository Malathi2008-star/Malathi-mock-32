import 'disaster_alert.dart';
import 'evacuation_plan.dart';
import 'learning_module.dart';
import 'medical_record.dart';
import 'pet_content.dart';

enum ReadinessTier {
  gettingStarted('Getting Started'),
  building('Building Readiness'),
  almostReady('Almost Ready'),
  fullyPrepared('Disaster Ready');

  const ReadinessTier(this.label);

  final String label;
}

class ReadinessPillar {
  const ReadinessPillar({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.total,
    required this.actionLabel,
  });

  final String id;
  final String title;
  final String subtitle;
  final int completed;
  final int total;
  final String actionLabel;

  double get progress =>
      total <= 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();

  bool get isComplete => total > 0 && completed >= total;
}

class PreparationProgressSnapshot {
  const PreparationProgressSnapshot({
    required this.pillars,
    required this.overallProgress,
    required this.tier,
    required this.completedPillarsCount,
    required this.nextActions,
  });

  final List<ReadinessPillar> pillars;
  final double overallProgress;
  final ReadinessTier tier;
  final int completedPillarsCount;
  final List<ReadinessPillar> nextActions;

  int get overallPercent => (overallProgress * 100).round();

  int get totalPillarsCount => pillars.length;

  factory PreparationProgressSnapshot.compute({
    required List<PetProfile> pets,
    required int totalPrepItems,
    required int completedPrepItems,
    required EvacuationPlan? evacuationPlan,
    required int customVetCount,
    required int customShelterCount,
    required int customContactCount,
    required List<MedicalRecord> medicalRecords,
    required Set<String> acknowledgedAlertIds,
    required Set<String> completedLessonIds,
  }) {
    final vaccinatedPets = pets.where((pet) => pet.isVaccinated).length;
    final petProfileDone = pets.isNotEmpty ? (vaccinatedPets == pets.length ? 2 : 1) : 0;

    final evacCompleted = evacuationPlan?.completedCoreFields ?? 0;
    const evacTotal = EvacuationPlan.totalCoreFields;

    final alertsReviewed = DisasterAlertDefaults.sampleAlerts
        .where((alert) => acknowledgedAlertIds.contains(alert.id))
        .length;
    final alertsTotal = DisasterAlertDefaults.sampleAlerts.length;

    final totalLessons = PetSafetyLearningContent.modules
        .fold<int>(0, (sum, m) => sum + m.lessons.length);
    final completedLessons = PetSafetyLearningContent.modules
        .fold<int>(0, (sum, m) => sum + m.completedLessonsCount(completedLessonIds));

    final contactsAndNetworkDone =
        (customVetCount > 0 ? 1 : 0) +
        (customShelterCount > 0 ? 1 : 0) +
        (customContactCount > 0 ? 1 : 0);

    final medicalDone = medicalRecords.isNotEmpty ? 1 : 0;

    final pillars = <ReadinessPillar>[
      ReadinessPillar(
        id: 'checklist',
        title: 'Emergency Go-Bag Checklist',
        subtitle: '$completedPrepItems of $totalPrepItems prep items packed or ready',
        completed: completedPrepItems,
        total: totalPrepItems,
        actionLabel: 'Open checklist',
      ),
      ReadinessPillar(
        id: 'evacuation',
        title: 'Evacuation Plan',
        subtitle: '$evacCompleted of $evacTotal core shelter & route details saved',
        completed: evacCompleted,
        total: evacTotal,
        actionLabel: evacuationPlan == null ? 'Create plan' : 'Edit plan',
      ),
      ReadinessPillar(
        id: 'pets',
        title: 'Pet Profiles & Vaccinations',
        subtitle: pets.isEmpty
            ? 'Register your pet details to personalize readiness'
            : '$vaccinatedPets of ${pets.length} registered pets vaccinated',
        completed: petProfileDone,
        total: 2,
        actionLabel: pets.isEmpty ? 'Add pet' : 'Manage pets',
      ),
      ReadinessPillar(
        id: 'network',
        title: 'Local Emergency Network',
        subtitle:
            'Saved: $customVetCount vet${customVetCount == 1 ? '' : 's'}, '
            '$customShelterCount shelter${customShelterCount == 1 ? '' : 's'}, '
            '$customContactCount contact${customContactCount == 1 ? '' : 's'}',
        completed: contactsAndNetworkDone,
        total: 3,
        actionLabel: 'Add contacts',
      ),
      ReadinessPillar(
        id: 'medical',
        title: 'Medical Records',
        subtitle: medicalRecords.isEmpty
            ? 'Log at least one vaccine, checkup, or allergy record'
            : '${medicalRecords.length} record${medicalRecords.length == 1 ? '' : 's'} stored offline',
        completed: medicalDone,
        total: 1,
        actionLabel: medicalRecords.isEmpty ? 'Add record' : 'View records',
      ),
      ReadinessPillar(
        id: 'alerts',
        title: 'Disaster Alerts Reviewed',
        subtitle: '$alertsReviewed of $alertsTotal sample alerts reviewed',
        completed: alertsReviewed,
        total: alertsTotal,
        actionLabel: 'Review alerts',
      ),
      ReadinessPillar(
        id: 'learning',
        title: 'Safety Learning Modules',
        subtitle: '$completedLessons of $totalLessons lessons completed',
        completed: completedLessons,
        total: totalLessons,
        actionLabel: 'Start learning',
      ),
    ];

    final overall = pillars.isEmpty
        ? 0.0
        : pillars.fold<double>(0.0, (sum, p) => sum + p.progress) /
            pillars.length;
    final completedCount = pillars.where((p) => p.isComplete).length;

    final ReadinessTier tier;
    if (overall >= 0.90) {
      tier = ReadinessTier.fullyPrepared;
    } else if (overall >= 0.65) {
      tier = ReadinessTier.almostReady;
    } else if (overall >= 0.30) {
      tier = ReadinessTier.building;
    } else {
      tier = ReadinessTier.gettingStarted;
    }

    final incomplete = pillars.where((p) => !p.isComplete).toList()
      ..sort((a, b) => a.progress.compareTo(b.progress));

    return PreparationProgressSnapshot(
      pillars: pillars,
      overallProgress: overall,
      tier: tier,
      completedPillarsCount: completedCount,
      nextActions: incomplete.take(3).toList(),
    );
  }
}
