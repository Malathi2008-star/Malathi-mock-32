import '../models/disaster_alert.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_shelter.dart';
import '../models/evacuation_plan.dart';
import '../models/learning_module.dart';
import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../models/vet_hospital.dart';

class ReadinessCategory {
  const ReadinessCategory({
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

  double get progress {
    if (total <= 0) {
      return 0.0;
    }
    return (completed / total).clamp(0.0, 1.0);
  }

  int get percent => (progress * 100).round();

  bool get isComplete => total > 0 && completed >= total;
}

class ReadinessSnapshot {
  const ReadinessSnapshot({
    required this.categories,
    required this.overallProgress,
    required this.statusLabel,
  });

  final List<ReadinessCategory> categories;
  final double overallProgress;
  final String statusLabel;

  int get overallPercent => (overallProgress * 100).round();

  int get completedCategoriesCount =>
      categories.where((category) => category.isComplete).length;

  List<ReadinessCategory> get nextActions =>
      categories.where((category) => !category.isComplete).take(3).toList();
}

abstract final class ReadinessTracker {
  static ReadinessSnapshot calculate({
    required List<PetProfile> pets,
    required Set<String> completedPrepIds,
    required List<PrepChecklistItem> customPrepItems,
    required EvacuationPlan? evacuationPlan,
    required List<VetHospital> customVets,
    required String? preferredVetId,
    required List<EmergencyShelter> customShelters,
    required String? preferredShelterId,
    required List<EmergencyContact> customContacts,
    required String? primaryContactId,
    required List<MedicalRecord> medicalRecords,
    required Set<String> acknowledgedAlertIds,
    required Set<String> completedLessonIds,
  }) {
    final totalPets = pets.length;
    final vaccinatedPets = pets.where((pet) => pet.isVaccinated).length;

    final allPrepItems = <PrepChecklistItem>[
      ...customPrepItems,
      ...PetReadyContent.readinessChecklist,
    ];
    final prepDone = allPrepItems
        .where((item) => completedPrepIds.contains(item.id))
        .length;

    final evacDone = evacuationPlan?.completedCoreFields ?? 0;

    final vetScore =
        (customVets.isNotEmpty ? 1 : 0) + (preferredVetId != null ? 1 : 0);
    final shelterScore = (customShelters.isNotEmpty ? 1 : 0) +
        (preferredShelterId != null ? 1 : 0);
    final contactScore = (customContacts.isNotEmpty ? 1 : 0) +
        (primaryContactId != null ? 1 : 0);

    final petsWithRecords = pets
        .where(
          (pet) => medicalRecords.any((record) => record.petId == pet.id),
        )
        .length;
    final medicalTotal = totalPets > 0 ? totalPets : 1;

    final totalAlerts = DisasterAlertDefaults.sampleAlerts.length;
    final alertsReviewed = DisasterAlertDefaults.sampleAlerts
        .where((alert) => acknowledgedAlertIds.contains(alert.id))
        .length;

    final totalModules = PetSafetyLearningContent.modules.length;
    final modulesCompleted = PetSafetyLearningContent.modules
        .where((module) => module.isCompleted(completedLessonIds))
        .length;

    final categories = <ReadinessCategory>[
      ReadinessCategory(
        id: 'pets',
        title: 'Pet Profiles & Vaccines',
        subtitle: totalPets == 0
            ? 'Register at least one pet profile.'
            : '$vaccinatedPets of $totalPets pets marked vaccinated.',
        completed: totalPets == 0 ? 0 : vaccinatedPets,
        total: totalPets == 0 ? 1 : totalPets,
        actionLabel: 'Manage Pets',
      ),
      ReadinessCategory(
        id: 'checklist',
        title: 'Emergency Go-Bag Checklist',
        subtitle: '$prepDone of ${allPrepItems.length} prep items packed.',
        completed: prepDone,
        total: allPrepItems.length,
        actionLabel: 'Open Checklist',
      ),
      ReadinessCategory(
        id: 'evac',
        title: 'Evacuation Plan',
        subtitle:
            '$evacDone of ${EvacuationPlan.totalCoreFields} plan fields completed.',
        completed: evacDone,
        total: EvacuationPlan.totalCoreFields,
        actionLabel: 'Edit Plan',
      ),
      ReadinessCategory(
        id: 'vet',
        title: 'Veterinary Hospital Setup',
        subtitle: vetScore == 2
            ? 'Verified clinic saved and pinned as primary.'
            : 'Save a local clinic and pin your primary vet.',
        completed: vetScore,
        total: 2,
        actionLabel: 'Open Vets',
      ),
      ReadinessCategory(
        id: 'shelter',
        title: 'Emergency Shelter Plan',
        subtitle: shelterScore == 2
            ? 'Shelter saved and pinned as primary.'
            : 'Add a pet-friendly shelter and pin your primary.',
        completed: shelterScore,
        total: 2,
        actionLabel: 'View Shelters',
      ),
      ReadinessCategory(
        id: 'contacts',
        title: 'Emergency Contacts',
        subtitle: contactScore == 2
            ? 'Custom contact saved and pinned as primary.'
            : 'Add a local contact and pin your primary hotline.',
        completed: contactScore,
        total: 2,
        actionLabel: 'Open Contacts',
      ),
      ReadinessCategory(
        id: 'medical',
        title: 'Medical Records Ready',
        subtitle: totalPets == 0
            ? 'Add a pet and log key health records.'
            : '$petsWithRecords of $totalPets pets have medical records.',
        completed: totalPets == 0 ? 0 : petsWithRecords,
        total: medicalTotal,
        actionLabel: 'Open Records',
      ),
      ReadinessCategory(
        id: 'alerts',
        title: 'Disaster Alerts Reviewed',
        subtitle: '$alertsReviewed of $totalAlerts sample alerts reviewed.',
        completed: alertsReviewed,
        total: totalAlerts,
        actionLabel: 'Review Alerts',
      ),
      ReadinessCategory(
        id: 'learning',
        title: 'Safety Learning Modules',
        subtitle: '$modulesCompleted of $totalModules modules completed.',
        completed: modulesCompleted,
        total: totalModules,
        actionLabel: 'Learn Now',
      ),
    ];

    final overallProgress = categories.isEmpty
        ? 0.0
        : categories
                .map((category) => category.progress)
                .reduce((a, b) => a + b) /
            categories.length;

    final percent = (overallProgress * 100).round();
    final String statusLabel;
    if (percent >= 90) {
      statusLabel = 'PetReady Pro';
    } else if (percent >= 65) {
      statusLabel = 'Well Prepared';
    } else if (percent >= 35) {
      statusLabel = 'Building Readiness';
    } else {
      statusLabel = 'Getting Started';
    }

    return ReadinessSnapshot(
      categories: categories,
      overallProgress: overallProgress,
      statusLabel: statusLabel,
    );
  }
}
