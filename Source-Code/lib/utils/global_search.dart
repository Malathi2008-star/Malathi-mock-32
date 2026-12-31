import '../models/care_reminder.dart';
import '../models/disaster_alert.dart';
import '../models/earthquake_safety_content.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_shelter.dart';
import '../models/fire_safety_content.dart';
import '../models/flood_safety_content.dart';
import '../models/learning_module.dart';
import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../models/vet_hospital.dart';

enum SearchCategory {
  pet('Pets'),
  guide('Guides'),
  safety('Safety'),
  vet('Vets'),
  shelter('Shelters'),
  contact('Contacts'),
  medical('Medical'),
  reminder('Reminders'),
  learning('Learning');

  const SearchCategory(this.label);

  final String label;
}

class SearchResultItem {
  const SearchResultItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.badge = '',
    this.targetId = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchCategory category;
  final String badge;
  final String targetId;
}

abstract final class GlobalSearchEngine {
  static const List<String> quickSuggestions = <String>[
    'Flood',
    'Fire',
    'Earthquake',
    'Heatstroke',
    '24/7',
    'Go-Bag',
    'Rabies',
    'Reminder',
    'Quiz',
    'Bruno',
  ];

  static List<SearchResultItem> search({
    required String query,
    required List<PetProfile> pets,
    required List<VetHospital> customVets,
    required List<EmergencyShelter> customShelters,
    required List<EmergencyContact> customContacts,
    required List<MedicalRecord> medicalRecords,
    List<CareReminder> reminders = const <CareReminder>[],
    SearchCategory? categoryFilter,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const <SearchResultItem>[];
    }

    final results = <SearchResultItem>[];

    bool matches(Iterable<String> fields) {
      for (final field in fields) {
        if (field.toLowerCase().contains(normalized)) {
          return true;
        }
      }
      return false;
    }

    String petNameFor(String petId) {
      for (final pet in pets) {
        if (pet.id == petId) {
          return pet.name;
        }
      }
      return 'Pet';
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.pet) {
      for (final pet in pets) {
        if (matches([
          pet.name,
          pet.breed,
          pet.species.label,
          pet.color,
          pet.microchipId,
          pet.notes,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_pet_${pet.id}',
              title: pet.name,
              subtitle: '${pet.species.label} • ${pet.breed} • ${pet.ageLabel}',
              category: SearchCategory.pet,
              badge: pet.isVaccinated ? 'Vaccinated' : 'Due',
              targetId: pet.id,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.guide) {
      for (final guide in PetReadyContent.emergencyGuides) {
        if (matches([
          guide.title,
          guide.summary,
          guide.category.label,
          guide.responseTime,
          ...guide.steps,
          ...guide.prepItems,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_guide_${guide.id}',
              title: guide.title,
              subtitle: guide.summary,
              category: SearchCategory.guide,
              badge: guide.category.label,
              targetId: guide.id,
            ),
          );
        }
      }

      if (matches([
        'evacuation',
        'planner',
        'route',
        'meeting point',
        'shelter plan',
      ])) {
        results.add(
          const SearchResultItem(
            id: 'search_special_evac',
            title: 'Pet Evacuation Planner',
            subtitle: 'Shelters, routes, vet contacts & shareable card.',
            category: SearchCategory.guide,
            badge: 'Planner',
            targetId: 'screen_evac',
          ),
        );
      }

      if (matches([
        'checklist',
        'go-bag',
        'readiness',
        'progress',
        'tracker',
      ])) {
        results.add(
          const SearchResultItem(
            id: 'search_special_checklist',
            title: 'Emergency Preparation Checklist',
            subtitle: 'Interactive go-bag items with custom reminders.',
            category: SearchCategory.guide,
            badge: 'Checklist',
            targetId: 'screen_checklist',
          ),
        );
        results.add(
          const SearchResultItem(
            id: 'search_special_progress',
            title: 'Preparation Progress Tracker',
            subtitle: 'Overall readiness score across all 7 safety pillars.',
            category: SearchCategory.guide,
            badge: 'Tracker',
            targetId: 'screen_progress',
          ),
        );
      }

      if (matches([
        'flood',
        'water',
        'storm',
        ...FloodSafetyContent.phaseGuides.map((g) => g.headline),
        ...FloodSafetyContent.phaseGuides.map((g) => g.summary),
      ])) {
        results.add(
          const SearchResultItem(
            id: 'search_special_flood',
            title: 'Flood Safety Instructions',
            subtitle: 'Before, during & after flood safety for all pets.',
            category: SearchCategory.guide,
            badge: 'Flood',
            targetId: 'screen_flood',
          ),
        );
      }

      if (matches([
        'fire',
        'smoke',
        'burn',
        ...FireSafetyContent.phaseGuides.map((g) => g.headline),
        ...FireSafetyContent.preventionTips.map((t) => t.title),
      ])) {
        results.add(
          const SearchResultItem(
            id: 'search_special_fire',
            title: 'Fire Emergency Safety',
            subtitle: 'Exit planning, smoke safety & prevention tips.',
            category: SearchCategory.guide,
            badge: 'Fire',
            targetId: 'screen_fire',
          ),
        );
      }

      if (matches([
        'earthquake',
        'quake',
        'aftershock',
        'tremor',
        ...EarthquakeSafetyContent.phaseGuides.map((g) => g.headline),
        ...EarthquakeSafetyContent.roomChecks.map((c) => c.title),
      ])) {
        results.add(
          const SearchResultItem(
            id: 'search_special_earthquake',
            title: 'Earthquake Safety Guidance',
            subtitle: 'Drop, Cover & Hold On plus room quake checks.',
            category: SearchCategory.guide,
            badge: 'Earthquake',
            targetId: 'screen_earthquake',
          ),
        );
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.safety) {
      for (final update in PetReadyContent.safetyUpdates) {
        if (matches([
          update.title,
          update.category,
          update.summary,
          update.recommendation,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_safety_${update.id}',
              title: update.title,
              subtitle: update.summary,
              category: SearchCategory.safety,
              badge: update.category,
              targetId: update.id,
            ),
          );
        }
      }

      for (final alert in DisasterAlertDefaults.sampleAlerts) {
        if (matches([
          alert.title,
          alert.type.label,
          alert.level.label,
          alert.area,
          alert.summary,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_alert_${alert.id}',
              title: alert.title,
              subtitle: '${alert.area} • ${alert.issuedLabel}',
              category: SearchCategory.safety,
              badge: alert.level.label,
              targetId: 'screen_alerts',
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.vet) {
      final allVets = <VetHospital>[
        ...customVets,
        ...VetDirectoryDefaults.sampleHospitals,
      ];
      for (final vet in allVets) {
        if (matches([
          vet.name,
          vet.address,
          vet.phone,
          vet.hours,
          ...vet.services,
          if (vet.isOpen24Hours) '24/7 emergency',
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_vet_${vet.id}',
              title: vet.name,
              subtitle: '${vet.address} • ${vet.phone}',
              category: SearchCategory.vet,
              badge: vet.isOpen24Hours ? '24/7' : 'Vet',
              targetId: vet.id,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.shelter) {
      final allShelters = <EmergencyShelter>[
        ...customShelters,
        ...EmergencyShelterDefaults.sampleShelters,
      ];
      for (final shelter in allShelters) {
        if (matches([
          shelter.name,
          shelter.address,
          shelter.phone,
          shelter.capacity,
          ...shelter.amenities,
          ...shelter.acceptedSpecies.map((s) => s.label),
          if (shelter.isOpen24Hours) '24/7 intake',
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_shelter_${shelter.id}',
              title: shelter.name,
              subtitle: '${shelter.address} • ${shelter.phone}',
              category: SearchCategory.shelter,
              badge: shelter.isOpen24Hours ? '24/7' : 'Shelter',
              targetId: shelter.id,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.contact) {
      final allContacts = <EmergencyContact>[
        ...customContacts,
        ...EmergencyContactDefaults.sampleContacts,
      ];
      for (final contact in allContacts) {
        if (matches([
          contact.name,
          contact.role,
          contact.phone,
          contact.altPhone,
          contact.category.label,
          contact.availability,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_contact_${contact.id}',
              title: contact.name,
              subtitle: '${contact.role} • ${contact.phone}',
              category: SearchCategory.contact,
              badge: contact.category.label,
              targetId: contact.id,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.medical) {
      for (final record in medicalRecords) {
        final petName = petNameFor(record.petId);
        if (matches([
          record.title,
          record.type.label,
          record.date,
          record.nextDueDate,
          record.vetName,
          record.clinicName,
          record.dosage,
          record.notes,
          petName,
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_medical_${record.id}',
              title: record.title,
              subtitle: '$petName • ${record.type.label} • ${record.date}',
              category: SearchCategory.medical,
              badge: record.type.label,
              targetId: record.petId,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.reminder) {
      for (final reminder in reminders) {
        final petLabel = reminder.petId.isEmpty
            ? 'All pets'
            : petNameFor(reminder.petId);
        if (matches([
          reminder.title,
          reminder.category.label,
          reminder.dueDate,
          reminder.notes,
          petLabel,
          'reminder',
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_reminder_${reminder.id}',
              title: reminder.title,
              subtitle: '$petLabel • Due ${reminder.dueDate}',
              category: SearchCategory.reminder,
              badge: reminder.isCompleted ? 'Done' : reminder.category.label,
              targetId: reminder.id,
            ),
          );
        }
      }
    }

    if (categoryFilter == null || categoryFilter == SearchCategory.learning) {
      for (final module in PetSafetyLearningContent.modules) {
        if (matches([
          module.title,
          module.summary,
          module.category,
          module.difficulty.label,
          'quiz',
          'learning',
          ...module.lessons.map((l) => l.title),
        ])) {
          results.add(
            SearchResultItem(
              id: 'search_learning_${module.id}',
              title: module.title,
              subtitle: '${module.lessons.length} lessons • ${module.durationLabel}',
              category: SearchCategory.learning,
              badge: module.difficulty.label,
              targetId: module.id,
            ),
          );
        }
      }
    }

    return results;
  }
}
