import 'package:material_ui/material_ui.dart';

import '../models/care_reminder.dart';
import '../models/disaster_alert.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_shelter.dart';
import '../models/evacuation_plan.dart';
import '../models/learning_module.dart';
import '../models/medical_record.dart';
import '../models/pet_content.dart';
import '../models/preparation_progress.dart';
import '../models/user_account.dart';
import '../models/vet_hospital.dart';
import '../services/auth_service.dart';
import '../services/pet_service.dart';
import '../theme/app_theme.dart';
import '../utils/global_search.dart';
import 'disaster_alerts_screen.dart';
import 'earthquake_safety_screen.dart';
import 'emergency_contacts_screen.dart';
import 'emergency_prep_checklist_screen.dart';
import 'emergency_shelters_screen.dart';
import 'evacuation_planner_screen.dart';
import 'fire_safety_screen.dart';
import 'flood_safety_screen.dart';
import 'global_search_screen.dart';
import 'learning_modules_screen.dart';
import 'medical_records_screen.dart';
import 'pet_registration_screen.dart';
import 'preparation_progress_screen.dart';
import 'profile_screen.dart';
import 'reminders_screen.dart';
import 'vet_hospitals_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.onSignOut,
    this.onSignOutAndForgetDevice,
    this.petService,
    this.authService,
    this.onProfileUpdated,
  });

  final UserAccount user;
  final VoidCallback onSignOut;
  final VoidCallback? onSignOutAndForgetDevice;
  final PetService? petService;
  final AuthService? authService;
  final ValueChanged<UserAccount>? onProfileUpdated;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

enum _PetSort {
  recent('Recent'),
  name('Name A-Z'),
  weight('Weight'),
  vaccinated('Vaccinated');

  const _PetSort(this.label);

  final String label;
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final PetService _petService;
  late final AuthService _authService;
  late UserAccount _user;
  final TextEditingController _petSearchController = TextEditingController();
  final TextEditingController _guideSearchController = TextEditingController();

  int _selectedTab = 0;
  AlertSeverity? _safetyFilter;
  PetSpecies? _speciesFilter;
  GuideCategory? _guideFilter;
  _PetSort _petSort = _PetSort.recent;
  String _petSearchQuery = '';
  String _guideSearchQuery = '';
  String? _activePetId;

  List<PetProfile> _pets = const <PetProfile>[];
  Set<String> _readUpdateIds = const <String>{};
  Set<String> _completedPrepIds = const <String>{};
  List<PrepChecklistItem> _customPrepItems = const <PrepChecklistItem>[];
  List<VetHospital> _customVetHospitals = const <VetHospital>[];
  String? _preferredVetId;
  List<EmergencyShelter> _customShelters = const <EmergencyShelter>[];
  String? _preferredShelterId;
  List<EmergencyContact> _customContacts = const <EmergencyContact>[];
  String? _primaryContactId;
  List<MedicalRecord> _medicalRecords = const <MedicalRecord>[];
  Set<String> _acknowledgedAlertIds = const <String>{};
  Set<String> _completedLessonIds = const <String>{};
  Map<String, int> _moduleQuizScores = const <String, int>{};
  List<CareReminder> _reminders = const <CareReminder>[];
  EvacuationPlan? _evacuationPlan;
  bool _isLoading = true;

  String get _displayName {
    final trimmed = _user.fullName.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    final prefix = _user.email.split('@').first;
    return prefix.isNotEmpty ? prefix : 'Pet Parent';
  }

  String get _firstName {
    final parts = _displayName.split(RegExp(r'\s+'));
    return parts.first.isNotEmpty ? parts.first : _displayName;
  }

  String get _initials {
    final parts = _displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'P';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  int get _unreadSafetyCount {
    return PetReadyContent.safetyUpdates
        .where((update) => !_readUpdateIds.contains(update.id))
        .length;
  }

  PetProfile? get _activePet {
    if (_pets.isEmpty) {
      return null;
    }
    for (final pet in _pets) {
      if (pet.id == _activePetId) {
        return pet;
      }
    }
    return _pets.first;
  }

  int get _vaccinatedPetCount => _pets.where((pet) => pet.isVaccinated).length;

  int get _duePetCount => _pets.length - _vaccinatedPetCount;

  List<PetProfile> get _homePreviewPets {
    final active = _activePet;
    if (active == null) {
      return const <PetProfile>[];
    }
    final ordered = <PetProfile>[
      active,
      ..._pets.where((pet) => pet.id != active.id),
    ];
    return ordered.take(2).toList();
  }

  List<PetProfile> get _filteredPets {
    final query = _petSearchQuery.trim().toLowerCase();
    final filtered = _pets.where((pet) {
      if (_speciesFilter != null && pet.species != _speciesFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return pet.name.toLowerCase().contains(query) ||
          pet.breed.toLowerCase().contains(query) ||
          pet.species.label.toLowerCase().contains(query) ||
          pet.color.toLowerCase().contains(query) ||
          pet.microchipId.toLowerCase().contains(query);
    }).toList();

    switch (_petSort) {
      case _PetSort.recent:
        break;
      case _PetSort.name:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case _PetSort.weight:
        filtered.sort((a, b) => b.weightKg.compareTo(a.weightKg));
      case _PetSort.vaccinated:
        filtered.sort((a, b) {
          if (a.isVaccinated == b.isVaccinated) {
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
          return a.isVaccinated ? -1 : 1;
        });
    }
    return filtered;
  }

  @override
  void initState() {
    super.initState();
    _petService = widget.petService ?? PetService();
    _authService = widget.authService ?? AuthService();
    _user = widget.user;
    _loadDashboardData();
  }

  @override
  void dispose() {
    _petSearchController.dispose();
    _guideSearchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user != oldWidget.user) {
      _user = widget.user;
    }
  }

  Future<void> _loadDashboardData() async {
    final pets = await _petService.loadPets(_user.email);
    final readIds = await _petService.loadReadUpdateIds(_user.email);
    final activePetId = await _petService.loadActivePetId(_user.email);
    final prepIds = await _petService.loadCompletedPrepIds(_user.email);
    final customPrep = await _petService.loadCustomPrepItems(_user.email);
    final customVets = await _petService.loadCustomVetHospitals(_user.email);
    final preferredVetId = await _petService.loadPreferredVetId(_user.email);
    final customShelters = await _petService.loadCustomShelters(_user.email);
    final preferredShelterId =
        await _petService.loadPreferredShelterId(_user.email);
    final customContacts = await _petService.loadCustomContacts(_user.email);
    final primaryContactId =
        await _petService.loadPrimaryContactId(_user.email);
    final medicalRecords = await _petService.loadMedicalRecords(_user.email);
    final ackAlerts = await _petService.loadAcknowledgedAlertIds(_user.email);
    final completedLessons =
        await _petService.loadCompletedLessonIds(_user.email);
    final quizScores = await _petService.loadModuleQuizScores(_user.email);
    final reminders = await _petService.loadReminders(_user.email);
    final evacPlan = await _petService.loadEvacuationPlan(_user.email);
    if (!mounted) {
      return;
    }
    setState(() {
      _pets = pets;
      _readUpdateIds = readIds;
      _completedPrepIds = prepIds;
      _customPrepItems = customPrep;
      _customVetHospitals = customVets;
      _preferredVetId = preferredVetId;
      _customShelters = customShelters;
      _preferredShelterId = preferredShelterId;
      _customContacts = customContacts;
      _primaryContactId = primaryContactId;
      _medicalRecords = medicalRecords;
      _acknowledgedAlertIds = ackAlerts;
      _completedLessonIds = completedLessons;
      _moduleQuizScores = quizScores;
      _reminders = reminders;
      _evacuationPlan = evacPlan;
      _activePetId = (activePetId != null &&
              pets.any((pet) => pet.id == activePetId))
          ? activePetId
          : (pets.isNotEmpty ? pets.first.id : null);
      _isLoading = false;
    });
  }

  List<EmergencyGuide> get _filteredEmergencyGuides {
    final query = _guideSearchQuery.trim().toLowerCase();
    return PetReadyContent.emergencyGuides.where((guide) {
      if (_guideFilter != null && guide.category != _guideFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return guide.title.toLowerCase().contains(query) ||
          guide.summary.toLowerCase().contains(query) ||
          guide.category.label.toLowerCase().contains(query) ||
          guide.steps.any((step) => step.toLowerCase().contains(query)) ||
          guide.prepItems.any((item) => item.toLowerCase().contains(query));
    }).toList();
  }

  List<PrepChecklistItem> get _allPrepItems => <PrepChecklistItem>[
        ..._customPrepItems,
        ...PetReadyContent.readinessChecklist,
      ];

  int get _completedPrepCount {
    return _allPrepItems
        .where((item) => _completedPrepIds.contains(item.id))
        .length;
  }

  PreparationProgressSnapshot get _readinessSnapshot {
    return PreparationProgressSnapshot.compute(
      pets: _pets,
      totalPrepItems: _allPrepItems.length,
      completedPrepItems: _completedPrepCount,
      evacuationPlan: _evacuationPlan,
      customVetCount: _customVetHospitals.length,
      customShelterCount: _customShelters.length,
      customContactCount: _customContacts.length,
      medicalRecords: _medicalRecords,
      acknowledgedAlertIds: _acknowledgedAlertIds,
      completedLessonIds: _completedLessonIds,
    );
  }

  Future<void> _openPreparationProgress() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PreparationProgressScreen(
          snapshot: _readinessSnapshot,
          ownerName: _displayName,
          onNavigatePillar: _handlePillarNavigation,
        ),
      ),
    );
  }

  void _handlePillarNavigation(String pillarId) {
    Navigator.of(context).pop();
    switch (pillarId) {
      case 'checklist':
        _openPrepChecklist();
      case 'evacuation':
        _openEvacuationPlanner();
      case 'pets':
        setState(() => _selectedTab = 1);
      case 'network':
        _openEmergencyContacts();
      case 'medical':
        _openMedicalRecords();
      case 'alerts':
        _openDisasterAlerts();
      case 'learning':
        _openLearningModules();
    }
  }

  Widget _buildReadinessTrackerCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final snapshot = _readinessSnapshot;

    return Card(
      key: const Key('readiness_tracker_card'),
      color: AppTheme.secondaryTeal.withValues(alpha: 0.10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openPreparationProgress,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryTeal.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: const Icon(
                      Icons.track_changes_rounded,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preparation Progress Tracker',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${snapshot.tier.label} • ${snapshot.completedPillarsCount}/${snapshot.totalPillarsCount} pillars complete',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${snapshot.overallPercent}%',
                    key: const Key('home_readiness_percent'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                child: LinearProgressIndicator(
                  value: snapshot.overallProgress,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.65),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.secondaryTeal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int get _pendingRemindersCount =>
      _reminders.where((r) => !r.isCompleted).length;

  int get _overdueRemindersCount {
    final now = DateTime.now();
    return _reminders.where((r) => r.isOverdue(now)).length;
  }

  Future<void> _openReminders() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RemindersScreen(
          pets: _pets,
          initialReminders: _reminders,
          onAddReminder: (reminder) async {
            final updated = await _petService.addReminder(
              email: _user.email,
              reminder: reminder,
            );
            if (mounted) {
              setState(() => _reminders = updated);
            }
            return updated;
          },
          onUpdateReminder: (reminder) async {
            final updated = await _petService.updateReminder(
              email: _user.email,
              reminder: reminder,
            );
            if (mounted) {
              setState(() => _reminders = updated);
            }
            return updated;
          },
          onToggleCompleted: (reminderId) async {
            final updated = await _petService.toggleReminderCompleted(
              email: _user.email,
              reminderId: reminderId,
            );
            if (mounted) {
              setState(() => _reminders = updated);
            }
            return updated;
          },
          onRemoveReminder: (reminderId) async {
            final updated = await _petService.removeReminder(
              email: _user.email,
              reminderId: reminderId,
            );
            if (mounted) {
              setState(() => _reminders = updated);
            }
            return updated;
          },
        ),
      ),
    );
  }

  int get _completedModulesCount => PetSafetyLearningContent.modules
      .where((m) => m.isCompleted(_completedLessonIds))
      .length;

  Future<void> _openLearningModules() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => LearningModulesScreen(
          initialCompletedLessonIds: _completedLessonIds,
          initialQuizScores: _moduleQuizScores,
          onToggleLesson: (lessonId) async {
            final updated = await _petService.toggleLessonCompleted(
              email: _user.email,
              lessonId: lessonId,
            );
            if (mounted) {
              setState(() => _completedLessonIds = updated);
            }
            return updated;
          },
          onSaveQuizScore: (moduleId, score) async {
            final updated = await _petService.saveModuleQuizScore(
              email: _user.email,
              moduleId: moduleId,
              score: score,
            );
            if (mounted) {
              setState(() => _moduleQuizScores = updated);
            }
            return updated;
          },
        ),
      ),
    );
  }

  int get _unreviewedAlertCount {
    return DisasterAlertDefaults.sampleAlerts
        .where((alert) => !_acknowledgedAlertIds.contains(alert.id))
        .length;
  }

  Future<void> _openDisasterAlerts() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DisasterAlertsScreen(
          initialAcknowledgedIds: _acknowledgedAlertIds,
          onToggleAcknowledge: (alertId) async {
            final updated = await _petService.toggleAlertAcknowledged(
              email: _user.email,
              alertId: alertId,
            );
            if (mounted) {
              setState(() => _acknowledgedAlertIds = updated);
            }
            return updated;
          },
          onOpenLinkedGuide: _openAlertLinkedGuide,
        ),
      ),
    );
  }

  void _openAlertLinkedGuide(String guideKey) {
    switch (guideKey) {
      case 'screen_flood':
        _openFloodSafety();
      case 'screen_fire':
        _openFireSafety();
      case 'screen_earthquake':
        _openEarthquakeSafety();
      case 'screen_evac':
        _openEvacuationPlanner();
      default:
        for (final guide in PetReadyContent.emergencyGuides) {
          if (guide.id == guideKey) {
            _openEmergencyGuide(guide);
            return;
          }
        }
        setState(() => _selectedTab = 2);
    }
  }

  Widget _buildAlertsBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unreviewed = _unreviewedAlertCount;
    final total = DisasterAlertDefaults.sampleAlerts.length;

    return Card(
      key: const Key('disaster_alerts_banner'),
      color: colors.errorContainer.withValues(alpha: 0.72),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openDisasterAlerts,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.16),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: colors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Disaster Alerts & Warnings',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onErrorContainer,
                      ),
                    ),
                    Text(
                      unreviewed > 0
                          ? '$unreviewed unreviewed of $total sample alerts'
                          : 'All $total sample alerts reviewed',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('open_disaster_alerts_button'),
                onPressed: _openDisasterAlerts,
                child: const Text('View'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openGlobalSearch({String initialQuery = ''}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GlobalSearchScreen(
          pets: _pets,
          customVets: _customVetHospitals,
          customShelters: _customShelters,
          customContacts: _customContacts,
          medicalRecords: _medicalRecords,
          reminders: _reminders,
          initialQuery: initialQuery,
          onSelectResult: _handleSearchSelection,
        ),
      ),
    );
  }

  void _handleSearchSelection(SearchResultItem item) {
    Navigator.of(context).pop();
    switch (item.category) {
      case SearchCategory.pet:
        PetProfile? matchedPet;
        for (final pet in _pets) {
          if (pet.id == item.targetId) {
            matchedPet = pet;
            break;
          }
        }
        if (matchedPet != null) {
          _openPetDetails(matchedPet);
        } else {
          setState(() => _selectedTab = 1);
        }
      case SearchCategory.guide:
        if (item.targetId == 'screen_flood') {
          _openFloodSafety();
        } else if (item.targetId == 'screen_fire') {
          _openFireSafety();
        } else if (item.targetId == 'screen_earthquake') {
          _openEarthquakeSafety();
        } else if (item.targetId == 'screen_evac') {
          _openEvacuationPlanner();
        } else if (item.targetId == 'screen_checklist') {
          _openPrepChecklist();
        } else if (item.targetId == 'screen_progress') {
          _openPreparationProgress();
        } else {
          for (final guide in PetReadyContent.emergencyGuides) {
            if (guide.id == item.targetId) {
              _openEmergencyGuide(guide);
              return;
            }
          }
          setState(() => _selectedTab = 2);
        }
      case SearchCategory.safety:
        if (item.targetId == 'screen_alerts') {
          _openDisasterAlerts();
          return;
        }
        for (final update in PetReadyContent.safetyUpdates) {
          if (update.id == item.targetId) {
            _openSafetyUpdate(update);
            return;
          }
        }
        setState(() => _selectedTab = 3);
      case SearchCategory.vet:
        _openVetHospitals();
      case SearchCategory.shelter:
        _openEmergencyShelters();
      case SearchCategory.contact:
        _openEmergencyContacts();
      case SearchCategory.medical:
        _openMedicalRecords(
          initialPetId: item.targetId.isNotEmpty ? item.targetId : null,
        );
      case SearchCategory.reminder:
        _openReminders();
      case SearchCategory.learning:
        _openLearningModules();
    }
  }

  Future<void> _openMedicalRecords({String? initialPetId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MedicalRecordsScreen(
          pets: _pets,
          initialRecords: _medicalRecords,
          initialPetId: initialPetId,
          ownerName: _displayName,
          onAddRecord: (record) async {
            final updated = await _petService.addMedicalRecord(
              email: _user.email,
              record: record,
            );
            if (mounted) {
              setState(() => _medicalRecords = updated);
            }
            return updated;
          },
          onUpdateRecord: (record) async {
            final updated = await _petService.updateMedicalRecord(
              email: _user.email,
              record: record,
            );
            if (mounted) {
              setState(() => _medicalRecords = updated);
            }
            return updated;
          },
          onRemoveRecord: (recordId) async {
            final updated = await _petService.removeMedicalRecord(
              email: _user.email,
              recordId: recordId,
            );
            if (mounted) {
              setState(() => _medicalRecords = updated);
            }
            return updated;
          },
        ),
      ),
    );
  }

  Future<void> _openEmergencyContacts() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EmergencyContactsScreen(
          initialCustomContacts: _customContacts,
          initialPrimaryContactId: _primaryContactId,
          ownerName: _displayName,
          onAddContact: (contact) async {
            final updated = await _petService.addCustomContact(
              email: _user.email,
              contact: contact,
            );
            if (mounted) {
              setState(() => _customContacts = updated);
            }
            return updated;
          },
          onRemoveContact: (contactId) async {
            final updated = await _petService.removeCustomContact(
              email: _user.email,
              contactId: contactId,
            );
            if (mounted) {
              setState(() {
                _customContacts = updated;
                if (_primaryContactId == contactId) {
                  _primaryContactId = null;
                }
              });
            }
            return updated;
          },
          onSetPrimary: (contactId) async {
            await _petService.setPrimaryContactId(
              email: _user.email,
              contactId: contactId,
            );
            if (mounted) {
              setState(() => _primaryContactId = contactId);
            }
          },
        ),
      ),
    );
  }

  Future<void> _openEmergencyShelters() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EmergencySheltersScreen(
          initialCustomShelters: _customShelters,
          initialPreferredShelterId: _preferredShelterId,
          onAddShelter: (shelter) async {
            final updated = await _petService.addCustomShelter(
              email: _user.email,
              shelter: shelter,
            );
            if (mounted) {
              setState(() => _customShelters = updated);
            }
            return updated;
          },
          onRemoveShelter: (shelterId) async {
            final updated = await _petService.removeCustomShelter(
              email: _user.email,
              shelterId: shelterId,
            );
            if (mounted) {
              setState(() {
                _customShelters = updated;
                if (_preferredShelterId == shelterId) {
                  _preferredShelterId = null;
                }
              });
            }
            return updated;
          },
          onSetPreferred: (shelterId) async {
            await _petService.setPreferredShelterId(
              email: _user.email,
              shelterId: shelterId,
            );
            if (mounted) {
              setState(() => _preferredShelterId = shelterId);
            }
          },
          onUseInEvacPlan: (shelter) async {
            final basePlan = _evacuationPlan ?? const EvacuationPlan();
            final updatedPlan = await _petService.saveEvacuationPlan(
              email: _user.email,
              plan: basePlan.copyWith(
                primaryShelter: '${shelter.name} — ${shelter.address}',
              ),
            );
            if (mounted) {
              setState(() => _evacuationPlan = updatedPlan);
            }
          },
        ),
      ),
    );
  }

  Future<void> _openVetHospitals() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VetHospitalsScreen(
          initialCustomHospitals: _customVetHospitals,
          initialPreferredVetId: _preferredVetId,
          onAddHospital: (hospital) async {
            final updated = await _petService.addCustomVetHospital(
              email: _user.email,
              hospital: hospital,
            );
            if (mounted) {
              setState(() => _customVetHospitals = updated);
            }
            return updated;
          },
          onRemoveHospital: (hospitalId) async {
            final updated = await _petService.removeCustomVetHospital(
              email: _user.email,
              hospitalId: hospitalId,
            );
            if (mounted) {
              setState(() {
                _customVetHospitals = updated;
                if (_preferredVetId == hospitalId) {
                  _preferredVetId = null;
                }
              });
            }
            return updated;
          },
          onSetPreferred: (hospitalId) async {
            await _petService.setPreferredVetId(
              email: _user.email,
              hospitalId: hospitalId,
            );
            if (mounted) {
              setState(() => _preferredVetId = hospitalId);
            }
          },
        ),
      ),
    );
  }

  Future<void> _openEarthquakeSafety() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EarthquakeSafetyScreen(
          onOpenChecklist: _openPrepChecklist,
          onOpenEvacuationPlanner: _openEvacuationPlanner,
        ),
      ),
    );
  }

  Future<void> _openFireSafety() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FireSafetyScreen(
          onOpenChecklist: _openPrepChecklist,
          onOpenEvacuationPlanner: _openEvacuationPlanner,
        ),
      ),
    );
  }

  Future<void> _openFloodSafety() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FloodSafetyScreen(
          onOpenChecklist: _openPrepChecklist,
          onOpenEvacuationPlanner: _openEvacuationPlanner,
        ),
      ),
    );
  }

  Future<void> _openEvacuationPlanner() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EvacuationPlannerScreen(
          pets: _pets,
          initialPlan: _evacuationPlan,
          ownerName: _displayName,
          onSavePlan: (plan) async {
            final saved = await _petService.saveEvacuationPlan(
              email: _user.email,
              plan: plan,
            );
            if (mounted) {
              setState(() => _evacuationPlan = saved);
            }
            return saved;
          },
        ),
      ),
    );
  }

  Future<void> _openPrepChecklist() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EmergencyPrepChecklistScreen(
          initialCompletedIds: _completedPrepIds,
          initialCustomItems: _customPrepItems,
          onToggleItem: (itemId) async {
            final updated = await _petService.togglePrepItem(
              email: _user.email,
              itemId: itemId,
            );
            if (mounted) {
              setState(() => _completedPrepIds = updated);
            }
            return updated;
          },
          onAddCustomItem: (item) async {
            final updated = await _petService.addCustomPrepItem(
              email: _user.email,
              item: item,
            );
            if (mounted) {
              setState(() => _customPrepItems = updated);
            }
            return updated;
          },
          onRemoveCustomItem: (itemId) async {
            final updated = await _petService.removeCustomPrepItem(
              email: _user.email,
              itemId: itemId,
            );
            if (mounted) {
              setState(() {
                _customPrepItems = updated;
                _completedPrepIds = Set<String>.from(_completedPrepIds)
                  ..remove(itemId);
              });
            }
            return updated;
          },
          onSetAllCompleted: (itemIds) async {
            final updated = await _petService.setCompletedPrepIds(
              email: _user.email,
              itemIds: itemIds,
            );
            if (mounted) {
              setState(() => _completedPrepIds = updated);
            }
            return updated;
          },
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final previousEmail = _user.email;
    final updatedUser = await Navigator.of(context).push<UserAccount>(
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          user: _user,
          petCount: _pets.length,
          onSaveProfile: ({
            required String fullName,
            required String email,
            required String mobile,
          }) {
            return _authService.updateProfile(
              currentEmail: _user.email,
              fullName: fullName,
              email: email,
              mobile: mobile,
            );
          },
        ),
      ),
    );
    if (updatedUser == null || !mounted) {
      return;
    }

    await _petService.migrateUserEmail(
      oldEmail: previousEmail,
      newEmail: updatedUser.email,
    );
    if (!mounted) {
      return;
    }

    setState(() => _user = updatedUser);
    widget.onProfileUpdated?.call(updatedUser);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
  }

  Future<void> _openAddPetSheet() async {
    final created = await Navigator.of(context).push<PetProfile>(
      MaterialPageRoute(
        builder: (_) => const PetRegistrationScreen(),
      ),
    );
    if (created == null || !mounted) {
      return;
    }

    final updated = await _petService.addPet(
      email: _user.email,
      pet: created,
    );
    if (_activePetId == null) {
      await _petService.setActivePetId(
        email: _user.email,
        petId: created.id,
      );
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _pets = updated;
      _activePetId ??= created.id;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${created.name} registered successfully!')),
      );
  }

  Future<void> _openEditPetScreen(PetProfile pet) async {
    final updatedProfile = await Navigator.of(context).push<PetProfile>(
      MaterialPageRoute(
        builder: (_) => PetRegistrationScreen(initialPet: pet),
      ),
    );
    if (updatedProfile == null || !mounted) {
      return;
    }

    final updated = await _petService.updatePet(
      email: _user.email,
      pet: updatedProfile,
    );
    if (!mounted) {
      return;
    }
    setState(() => _pets = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${updatedProfile.name} profile updated.')),
      );
  }

  Future<void> _setActivePet(PetProfile pet) async {
    if (_activePet?.id == pet.id) {
      return;
    }
    await _petService.setActivePetId(email: _user.email, petId: pet.id);
    if (!mounted) {
      return;
    }
    setState(() => _activePetId = pet.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${pet.name} set as active pet.')),
      );
  }

  Future<void> _toggleVaccination(PetProfile pet) async {
    final updated = await _petService.togglePetVaccination(
      email: _user.email,
      petId: pet.id,
    );
    if (!mounted) {
      return;
    }
    final nextStatus = !pet.isVaccinated ? 'Vaccinated' : 'Due';
    setState(() => _pets = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${pet.name} marked as $nextStatus.')),
      );
  }

  Future<void> _confirmAndRemovePet(PetProfile pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 32,
          ),
          title: Text('Remove ${pet.name}?'),
          content: Text(
            'This will remove ${pet.name} (${pet.breed}) from your registered pets. You can undo right after.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_remove_pet_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }
    await _removePet(pet);
  }

  Future<void> _removePet(PetProfile pet) async {
    final updated = await _petService.removePet(
      email: _user.email,
      petId: pet.id,
    );
    final nextActive = await _petService.loadActivePetId(_user.email);
    if (!mounted) {
      return;
    }
    setState(() {
      _pets = updated;
      _activePetId = nextActive ?? (updated.isNotEmpty ? updated.first.id : null);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${pet.name} removed from your pets.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await _petService.addPet(
                email: _user.email,
                pet: pet,
              );
              if (!mounted) {
                return;
              }
              setState(() {
                _pets = restored;
                _activePetId ??= pet.id;
              });
            },
          ),
        ),
      );
  }

  Future<void> _openPetDetails(PetProfile pet) async {
    final isActive = _activePet?.id == pet.id;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _PetDetailSheet(
        pet: pet,
        isActive: isActive,
        onSetActive: () {
          Navigator.of(sheetContext).pop();
          _setActivePet(pet);
        },
        onToggleVaccination: () {
          Navigator.of(sheetContext).pop();
          _toggleVaccination(pet);
        },
        onOpenMedicalRecords: () {
          Navigator.of(sheetContext).pop();
          _openMedicalRecords(initialPetId: pet.id);
        },
        onEdit: () {
          Navigator.of(sheetContext).pop();
          _openEditPetScreen(pet);
        },
        onRemove: () {
          Navigator.of(sheetContext).pop();
          _confirmAndRemovePet(pet);
        },
      ),
    );
  }

  void _clearPetFilters() {
    _petSearchController.clear();
    setState(() {
      _petSearchQuery = '';
      _speciesFilter = null;
      _petSort = _PetSort.recent;
    });
  }

  Future<void> _openEmergencyGuide(EmergencyGuide guide) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EmergencyGuideSheet(guide: guide),
    );
  }

  Future<void> _openSafetyUpdate(SafetyUpdate update) async {
    if (!_readUpdateIds.contains(update.id)) {
      final updatedRead = await _petService.markUpdateRead(
        email: _user.email,
        updateId: update.id,
      );
      if (mounted) {
        setState(() => _readUpdateIds = updatedRead);
      }
    }

    if (!mounted) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _SafetyUpdateSheet(update: update),
    );
  }

  Future<void> _confirmSignOut() async {
    var forgetDevice = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              icon: const Icon(
                Icons.logout_rounded,
                color: AppTheme.primaryCoral,
                size: 30,
              ),
              title: const Text('Sign out of PetReady?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your pets, records, and safety plans stay saved locally on this device.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (widget.onSignOutAndForgetDevice != null) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      onTap: () => setDialogState(
                        () => forgetDevice = !forgetDevice,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            key: const Key('forget_device_checkbox'),
                            value: forgetDevice,
                            visualDensity: VisualDensity.compact,
                            onChanged: (value) => setDialogState(
                              () => forgetDevice = value ?? false,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Forget my saved email on this device',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  key: const Key('cancel_logout_button'),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('confirm_logout_button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Sign out'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    if (forgetDevice && widget.onSignOutAndForgetDevice != null) {
      widget.onSignOutAndForgetDevice!();
    } else {
      widget.onSignOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildHomeTab(context),
      _buildPetsTab(context),
      _buildEmergencyTab(context),
      _buildSafetyTab(context),
    ];

    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey<int>(_selectedTab),
                  child: pages[_selectedTab],
                ),
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety_rounded),
            label: 'Emergency',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: 'Safety',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      key: const Key('dashboard_home_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppTheme.primaryCoral,
              child: Text(
                _initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, $_firstName!',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _displayName,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('home_search_icon_button'),
              tooltip: 'Search PetReady',
              onPressed: () => _openGlobalSearch(),
              icon: const Icon(Icons.search_rounded),
            ),
            IconButton(
              key: const Key('edit_profile_button'),
              tooltip: 'Edit profile',
              onPressed: _openEditProfile,
              icon: const Icon(Icons.manage_accounts_outlined),
            ),
            IconButton(
              key: const Key('dashboard_sign_out_button'),
              tooltip: 'Sign out',
              onPressed: _confirmSignOut,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InkWell(
          key: const Key('home_search_bar'),
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          onTap: () => _openGlobalSearch(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.75),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: colors.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search pets, guides, vets, shelters, records...',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(
                  Icons.tune_rounded,
                  color: colors.onSurfaceVariant,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildHeroCard(context),
        const SizedBox(height: 14),
        _buildAlertsBanner(context),
        const SizedBox(height: 12),
        _buildReadinessTrackerCard(context),
        const SizedBox(height: 18),
        Text(
          'Quick Access',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        _buildQuickAccessStrip(context),
        const SizedBox(height: 18),
        _SectionHeader(
          title: 'Registered Pets',
          actionLabel: 'Manage',
          onAction: () => setState(() => _selectedTab = 1),
        ),
        const SizedBox(height: 10),
        if (_pets.isEmpty)
          _EmptyPetsCard(onAddPet: _openAddPetSheet)
        else ...[
          ..._homePreviewPets.map(
            (pet) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PetCard(
                pet: pet,
                isActive: _activePet?.id == pet.id,
                onTap: () => _openPetDetails(pet),
                onSetActive: () => _setActivePet(pet),
                onToggleVaccination: () => _toggleVaccination(pet),
                onEdit: () => _openEditPetScreen(pet),
                onRemove: () => _confirmAndRemovePet(pet),
              ),
            ),
          ),
          if (_pets.length > 2)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _selectedTab = 1),
                icon: const Icon(Icons.pets_rounded, size: 16),
                label: Text(
                  'View ${_pets.length - 2} more pet${_pets.length - 2 == 1 ? '' : 's'}',
                ),
              ),
            ),
        ],
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Emergency Guides',
          actionLabel: 'View all',
          onAction: () => setState(() => _selectedTab = 2),
        ),
        const SizedBox(height: 10),
        ...PetReadyContent.emergencyGuides.take(2).map(
              (guide) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _EmergencyGuideCard(
                  guide: guide,
                  onTap: () => _openEmergencyGuide(guide),
                ),
              ),
            ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Safety Updates',
          actionLabel: 'View all',
          onAction: () => setState(() => _selectedTab = 3),
        ),
        const SizedBox(height: 10),
        ...PetReadyContent.safetyUpdates.take(2).map(
              (update) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SafetyUpdateCard(
                  update: update,
                  isRead: _readUpdateIds.contains(update.id),
                  onTap: () => _openSafetyUpdate(update),
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildQuickAccessStrip(BuildContext context) {
    final actions = <Widget>[
      _QuickActionTile(
        key: const Key('quick_evac_plan'),
        icon: Icons.directions_run_rounded,
        label: 'Evac Plan',
        color: AppTheme.primaryCoral,
        onTap: _openEvacuationPlanner,
      ),
      _QuickActionTile(
        key: const Key('quick_checklist'),
        icon: Icons.checklist_rounded,
        label: 'Checklist',
        color: AppTheme.secondaryTeal,
        onTap: _openPrepChecklist,
      ),
      _QuickActionTile(
        key: const Key('quick_vets'),
        icon: Icons.local_hospital_rounded,
        label: 'Vets',
        color: const Color(0xFF0F766E),
        onTap: _openVetHospitals,
      ),
      _QuickActionTile(
        key: const Key('quick_shelters'),
        icon: Icons.home_work_rounded,
        label: 'Shelters',
        color: const Color(0xFF1A5F7A),
        onTap: _openEmergencyShelters,
      ),
      _QuickActionTile(
        key: const Key('quick_contacts'),
        icon: Icons.contact_phone_rounded,
        label: 'Contacts',
        color: Theme.of(context).colorScheme.error,
        onTap: _openEmergencyContacts,
      ),
      _QuickActionTile(
        key: const Key('quick_medical'),
        icon: Icons.medical_information_rounded,
        label: 'Medical',
        color: const Color(0xFF4F46E5),
        onTap: () => _openMedicalRecords(),
      ),
      _QuickActionTile(
        key: const Key('quick_reminders'),
        icon: Icons.notifications_active_rounded,
        label: 'Reminders',
        color: const Color(0xFFB45309),
        onTap: _openReminders,
      ),
      _QuickActionTile(
        key: const Key('quick_learn'),
        icon: Icons.school_rounded,
        label: 'Learn',
        color: const Color(0xFF4338CA),
        onTap: _openLearningModules,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: actions
            .map(
              (tile) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: tile,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryCoral, Color(0xFFC8553D)],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryCoral.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PETREADY DASHBOARD',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Welcome back, $_displayName',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _user.email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _MetricTile(
                value: '${_pets.length}',
                label: 'Pets',
              ),
              const SizedBox(width: 10),
              _MetricTile(
                value: '${PetReadyContent.emergencyGuides.length}',
                label: 'Guides',
              ),
              const SizedBox(width: 10),
              _MetricTile(
                value: '$_unreadSafetyCount',
                label: 'Unread',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPetsTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filteredPets = _filteredPets;
    final hasActiveFilters =
        _speciesFilter != null || _petSearchQuery.trim().isNotEmpty;

    return ListView(
      key: const Key('dashboard_pets_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registered Pets',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${_pets.length} pet${_pets.length == 1 ? '' : 's'} linked to $_firstName',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('add_pet_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
              ),
              onPressed: _openAddPetSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add pet'),
            ),
          ],
        ),
        if (_pets.isNotEmpty) ...[
          const SizedBox(height: 16),
          _PetSummaryStrip(
            totalCount: _pets.length,
            vaccinatedCount: _vaccinatedPetCount,
            dueCount: _duePetCount,
            activePetName: _activePet?.name ?? '',
          ),
          const SizedBox(height: 12),
          Card(
            key: const Key('medical_records_card'),
            color: AppTheme.secondaryTeal.withValues(alpha: 0.10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openMedicalRecords(),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryTeal.withValues(alpha: 0.16),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                      ),
                      child: const Icon(
                        Icons.medical_information_rounded,
                        color: AppTheme.secondaryTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pet Medical Records',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${_medicalRecords.length} record${_medicalRecords.length == 1 ? '' : 's'} • Vaccines, meds & vet notes.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      key: const Key('open_medical_records_button'),
                      onPressed: () => _openMedicalRecords(),
                      child: const Text('Manage'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('pet_search_field'),
                  controller: _petSearchController,
                  onChanged: (value) =>
                      setState(() => _petSearchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search by name, breed, or chip ID',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _petSearchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _petSearchController.clear();
                              setState(() => _petSearchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<_PetSort>(
                key: const Key('pet_sort_button'),
                tooltip: 'Sort pets',
                initialValue: _petSort,
                onSelected: (sort) => setState(() => _petSort = sort),
                icon: const Icon(Icons.sort_rounded),
                itemBuilder: (context) => _PetSort.values
                    .map(
                      (sort) => PopupMenuItem<_PetSort>(
                        value: sort,
                        child: Row(
                          children: [
                            Icon(
                              sort == _petSort
                                  ? Icons.check_rounded
                                  : Icons.circle_outlined,
                              size: 16,
                              color: sort == _petSort
                                  ? AppTheme.secondaryTeal
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(sort.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('pet_species_filter_all'),
                  label: Text('All (${_pets.length})'),
                  selected: _speciesFilter == null,
                  onSelected: (_) => setState(() => _speciesFilter = null),
                ),
                ...PetSpecies.values.map((species) {
                  final count = _pets
                      .where((pet) => pet.species == species)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      key: Key('pet_species_filter_${species.name}'),
                      label: Text(
                        count > 0 ? '${species.label} ($count)' : species.label,
                      ),
                      selected: _speciesFilter == species,
                      onSelected: (_) => setState(
                        () => _speciesFilter =
                            _speciesFilter == species ? null : species,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_pets.isEmpty)
          _EmptyPetsCard(onAddPet: _openAddPetSheet)
        else if (filteredPets.isEmpty && hasActiveFilters)
          _NoMatchingPetsCard(onClearFilters: _clearPetFilters)
        else
          ...filteredPets.map(
            (pet) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PetCard(
                pet: pet,
                isActive: _activePet?.id == pet.id,
                onTap: () => _openPetDetails(pet),
                onSetActive: () => _setActivePet(pet),
                onToggleVaccination: () => _toggleVaccination(pet),
                onEdit: () => _openEditPetScreen(pet),
                onRemove: () => _confirmAndRemovePet(pet),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmergencyTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totalPrep = _allPrepItems.length;
    final donePrep = _completedPrepCount;
    final prepProgress = totalPrep == 0 ? 0.0 : donePrep / totalPrep;
    final guides = _filteredEmergencyGuides;

    return ListView(
      key: const Key('dashboard_emergency_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Emergency Guides',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'First-aid steps and disaster preparation guides for your pets.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          key: const Key('prep_readiness_card'),
          color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openPrepChecklist,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.checklist_rounded,
                        color: AppTheme.secondaryTeal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Emergency Preparation Checklist',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.secondaryTeal,
                          ),
                        ),
                      ),
                      Text(
                        '$donePrep/$totalPrep',
                        key: const Key('prep_readiness_ratio'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.secondaryTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    child: LinearProgressIndicator(
                      value: prepProgress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.65),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.secondaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$donePrep of $totalPrep prep items ready',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const Key('open_prep_checklist_button'),
                        onPressed: _openPrepChecklist,
                        child: const Text('Open list'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('evacuation_planner_card'),
          color: AppTheme.primaryCoral.withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openEvacuationPlanner,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCoral.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.directions_run_rounded,
                      color: AppTheme.primaryCoral,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pet Evacuation Planner',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _evacuationPlan == null
                              ? 'Set safe shelters, vet contacts, and exit routes.'
                              : '${_evacuationPlan!.completedCoreFields}/${EvacuationPlan.totalCoreFields} details ready'
                                  '${_evacuationPlan!.primaryShelter.isNotEmpty ? ' • ${_evacuationPlan!.primaryShelter}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_evacuation_planner_button'),
                    onPressed: _openEvacuationPlanner,
                    child: Text(_evacuationPlan == null ? 'Plan' : 'Edit'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('flood_safety_card'),
          color: const Color(0xFF1A5F7A).withValues(alpha: 0.12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openFloodSafety,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A5F7A).withValues(alpha: 0.18),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: Color(0xFF1A5F7A),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Flood Safety Instructions',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Before, during & after steps for dogs, cats, and small pets.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_flood_safety_button'),
                    onPressed: _openFloodSafety,
                    child: const Text('Read'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('fire_safety_card'),
          color: const Color(0xFFB33939).withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openFireSafety,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB33939).withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFB33939),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fire Emergency Safety',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Exit planning, smoke safety & home fire prevention tips.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_fire_safety_button'),
                    onPressed: _openFireSafety,
                    child: const Text('Read'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('earthquake_safety_card'),
          color: const Color(0xFF5D4037).withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openEarthquakeSafety,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D4037).withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.vibration_rounded,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Earthquake Safety Guidance',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Drop/Cover/Hold On, room checks & aftershock safety.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_earthquake_safety_button'),
                    onPressed: _openEarthquakeSafety,
                    child: const Text('Read'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('vet_hospitals_card'),
          color: AppTheme.secondaryTeal.withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openVetHospitals,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryTeal.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: AppTheme.secondaryTeal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Veterinary Hospitals',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_customVetHospitals.length + VetDirectoryDefaults.sampleHospitals.length} clinics • 24/7 emergency contacts & saved vets.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_vet_hospitals_button'),
                    onPressed: _openVetHospitals,
                    child: const Text('Browse'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('emergency_shelters_card'),
          color: AppTheme.primaryCoral.withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openEmergencyShelters,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCoral.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      color: AppTheme.primaryCoral,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pet-Friendly Emergency Shelters',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_customShelters.length + EmergencyShelterDefaults.sampleShelters.length} shelters • Filter by pet type & 24/7 intake.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_emergency_shelters_button'),
                    onPressed: _openEmergencyShelters,
                    child: const Text('View'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('emergency_contacts_card'),
          color: colors.errorContainer.withValues(alpha: 0.45),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openEmergencyContacts,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.error.withValues(alpha: 0.14),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Icon(
                      Icons.contact_phone_rounded,
                      color: colors.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency Contacts',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_customContacts.length + EmergencyContactDefaults.sampleContacts.length} contacts • Vet hotlines, rescue & backup helpers.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    key: const Key('open_emergency_contacts_button'),
                    onPressed: _openEmergencyContacts,
                    child: const Text('View'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.errorContainer.withValues(alpha: 0.72),
            borderRadius: const BorderRadius.all(Radius.circular(18)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'These guides support preparation and first aid only. For severe distress, head to the nearest emergency vet clinic immediately.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('guide_search_field'),
          controller: _guideSearchController,
          onChanged: (value) => setState(() => _guideSearchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search first aid, go-bag, flood, or fire',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _guideSearchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _guideSearchController.clear();
                      setState(() => _guideSearchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                key: const Key('guide_filter_all'),
                label: Text('All (${PetReadyContent.emergencyGuides.length})'),
                selected: _guideFilter == null,
                onSelected: (_) => setState(() => _guideFilter = null),
              ),
              ...GuideCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    key: Key('guide_filter_${category.name}'),
                    label: Text(category.label),
                    selected: _guideFilter == category,
                    onSelected: (_) => setState(
                      () => _guideFilter =
                          _guideFilter == category ? null : category,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (guides.isEmpty)
          Card(
            color: colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 34,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No matching guides',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _guideSearchController.clear();
                      setState(() {
                        _guideSearchQuery = '';
                        _guideFilter = null;
                      });
                    },
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ),
          )
        else
          ...guides.map(
            (guide) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _EmergencyGuideCard(
                guide: guide,
                onTap: () => _openEmergencyGuide(guide),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSafetyTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final filtered = _safetyFilter == null
        ? PetReadyContent.safetyUpdates
        : PetReadyContent.safetyUpdates
            .where((update) => update.severity == _safetyFilter)
            .toList();

    return ListView(
      key: const Key('dashboard_safety_list'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          'Safety Updates',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Curated seasonal advisories and wellness reminders.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        _buildAlertsBanner(context),
        const SizedBox(height: 12),
        Card(
          key: const Key('learning_modules_card'),
          color: const Color(0xFF4F46E5).withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openLearningModules,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pet Safety Learning Modules',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '$_completedModulesCount/${PetSafetyLearningContent.modules.length} modules completed • Lessons & quizzes',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('open_learning_modules_button'),
                    onPressed: _openLearningModules,
                    child: const Text('Learn'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          key: const Key('reminders_card'),
          color: AppTheme.primaryCoral.withValues(alpha: 0.10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openReminders,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCoral.withValues(alpha: 0.16),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: AppTheme.primaryCoral,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vaccination & Safety Reminders',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _overdueRemindersCount > 0
                              ? '$_pendingRemindersCount pending • $_overdueRemindersCount overdue'
                              : '$_pendingRemindersCount pending • Boosters & kit checks',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('open_reminders_button'),
                    onPressed: _openReminders,
                    child: const Text('View'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _safetyFilter == null,
              onSelected: (_) => setState(() => _safetyFilter = null),
            ),
            ChoiceChip(
              label: const Text('High'),
              selected: _safetyFilter == AlertSeverity.high,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.high),
            ),
            ChoiceChip(
              label: const Text('Moderate'),
              selected: _safetyFilter == AlertSeverity.moderate,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.moderate),
            ),
            ChoiceChip(
              label: const Text('Info'),
              selected: _safetyFilter == AlertSeverity.info,
              onSelected: (_) =>
                  setState(() => _safetyFilter = AlertSeverity.info),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...filtered.map(
          (update) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SafetyUpdateCard(
              update: update,
              isRead: _readUpdateIds.contains(update.id),
              onTap: () => _openSafetyUpdate(update),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: const BorderRadius.all(Radius.circular(14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _EmptyPetsCard extends StatelessWidget {
  const _EmptyPetsCard({required this.onAddPet});

  final VoidCallback onAddPet;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              Icons.pets_outlined,
              size: 36,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              'No pets registered yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your companion to keep health and safety details handy.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: onAddPet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Register a pet'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetSummaryStrip extends StatelessWidget {
  const _PetSummaryStrip({
    required this.totalCount,
    required this.vaccinatedCount,
    required this.dueCount,
    required this.activePetName,
  });

  final int totalCount;
  final int vaccinatedCount;
  final int dueCount;
  final String activePetName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SummaryStat(
                label: 'Total',
                value: '$totalCount',
                color: AppTheme.primaryCoral,
              ),
              _SummaryStat(
                label: 'Vaccinated',
                value: '$vaccinatedCount',
                color: AppTheme.secondaryTeal,
              ),
              _SummaryStat(
                label: 'Due',
                value: '$dueCount',
                color: dueCount > 0 ? colors.error : colors.onSurfaceVariant,
              ),
            ],
          ),
          if (activePetName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppTheme.primaryCoral,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Active pet: $activePetName',
                    key: const Key('active_pet_banner_text'),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _NoMatchingPetsCard extends StatelessWidget {
  const _NoMatchingPetsCard({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 36,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              'No matching pets',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Try a different name, breed, or species filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              key: const Key('clear_pet_filters_button'),
              onPressed: onClearFilters,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({
    required this.pet,
    required this.isActive,
    required this.onTap,
    required this.onSetActive,
    required this.onToggleVaccination,
    required this.onEdit,
    required this.onRemove,
  });

  final PetProfile pet;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onSetActive;
  final VoidCallback onToggleVaccination;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeColor = pet.species == PetSpecies.cat
        ? AppTheme.secondaryTeal
        : AppTheme.primaryCoral;
    final extraDetails = <String>[
      pet.species.label,
      if (pet.gender != PetGender.unknown) pet.gender.label,
      if (pet.color.trim().isNotEmpty) pet.color.trim(),
      if (pet.microchipId.trim().isNotEmpty) 'ID: ${pet.microchipId.trim()}',
    ].join(' • ');

    return Card(
      key: Key('pet_card_${pet.id}'),
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        side: isActive
            ? const BorderSide(color: AppTheme.primaryCoral, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Icon(Icons.pets_rounded, color: badgeColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                pet.name,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(width: 6),
                              Container(
                                key: Key('active_badge_${pet.id}'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryCoral.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(999),
                                  ),
                                ),
                                child: const Text(
                                  'Primary',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryCoral,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pet.breed} • ${pet.ageLabel} • ${pet.weightKg.toStringAsFixed(1)} kg',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (extraDetails.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            extraDetails,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('set_active_pet_${pet.id}'),
                    tooltip: isActive
                        ? '${pet.name} is active'
                        : 'Set ${pet.name} as active',
                    onPressed: onSetActive,
                    icon: Icon(
                      isActive ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isActive
                          ? AppTheme.primaryCoral
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  InkWell(
                    key: Key('toggle_vaccine_${pet.id}'),
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    onTap: onToggleVaccination,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (pet.isVaccinated
                                ? AppTheme.secondaryTeal
                                : colors.error)
                            .withValues(alpha: 0.14),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(999),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            pet.isVaccinated
                                ? Icons.verified_rounded
                                : Icons.schedule_rounded,
                            size: 14,
                            color: pet.isVaccinated
                                ? AppTheme.secondaryTeal
                                : colors.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            pet.isVaccinated ? 'Vaccinated' : 'Due',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: pet.isVaccinated
                                  ? AppTheme.secondaryTeal
                                  : colors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Edit ${pet.name}',
                    visualDensity: VisualDensity.compact,
                    onPressed: onEdit,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    key: Key('remove_pet_${pet.id}'),
                    tooltip: 'Remove ${pet.name}',
                    visualDensity: VisualDensity.compact,
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetDetailSheet extends StatelessWidget {
  const _PetDetailSheet({
    required this.pet,
    required this.isActive,
    required this.onSetActive,
    required this.onToggleVaccination,
    required this.onOpenMedicalRecords,
    required this.onEdit,
    required this.onRemove,
  });

  final PetProfile pet;
  final bool isActive;
  final VoidCallback onSetActive;
  final VoidCallback onToggleVaccination;
  final VoidCallback onOpenMedicalRecords;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.primaryCoral.withValues(alpha: 0.14),
                  child: const Icon(
                    Icons.pets_rounded,
                    color: AppTheme.primaryCoral,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${pet.species.label} • ${pet.breed}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _DetailRow(label: 'Age', value: pet.ageLabel),
            _DetailRow(
              label: 'Weight',
              value: '${pet.weightKg.toStringAsFixed(1)} kg',
            ),
            _DetailRow(label: 'Gender', value: pet.gender.label),
            if (pet.color.trim().isNotEmpty)
              _DetailRow(label: 'Coat / Color', value: pet.color.trim()),
            if (pet.microchipId.trim().isNotEmpty)
              _DetailRow(
                label: 'Microchip ID',
                value: pet.microchipId.trim(),
              ),
            _DetailRow(
              label: 'Vaccinations',
              value: pet.isVaccinated ? 'Up to date' : 'Due for review',
            ),
            if (pet.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Care notes',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.secondaryTeal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(pet.notes.trim()),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (!isActive) ...[
              FilledButton.icon(
                onPressed: onSetActive,
                icon: const Icon(Icons.star_rounded),
                label: const Text('Set as primary pet'),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: onToggleVaccination,
              icon: const Icon(Icons.vaccines_outlined),
              label: Text(
                pet.isVaccinated
                    ? 'Mark vaccination as due'
                    : 'Mark as vaccinated',
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('detail_medical_records_button'),
              onPressed: onOpenMedicalRecords,
              icon: const Icon(Icons.medical_information_outlined),
              label: const Text('Medical records'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error),
                    ),
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyGuideCard extends StatelessWidget {
  const _EmergencyGuideCard({
    required this.guide,
    required this.onTap,
  });

  final EmergencyGuide guide;
  final VoidCallback onTap;

  Color _accent(ColorScheme colors) {
    switch (guide.severity) {
      case AlertSeverity.high:
        return colors.error;
      case AlertSeverity.moderate:
        return AppTheme.primaryCoral;
      case AlertSeverity.info:
        return AppTheme.secondaryTeal;
    }
  }

  IconData _icon() {
    switch (guide.category) {
      case GuideCategory.firstAid:
        return Icons.health_and_safety_rounded;
      case GuideCategory.disasterPrep:
        return Icons.thunderstorm_outlined;
      case GuideCategory.emergencyKit:
        return Icons.medical_services_outlined;
      case GuideCategory.evacuation:
        return Icons.directions_run_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _accent(colors);

    return Card(
      key: Key('guide_card_${guide.id}'),
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                ),
                child: Icon(_icon(), color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            guide.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          guide.responseTime,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      guide.category.label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.secondaryTeal,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      guide.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyUpdateCard extends StatelessWidget {
  const _SafetyUpdateCard({
    required this.update,
    required this.isRead,
    required this.onTap,
  });

  final SafetyUpdate update;
  final bool isRead;
  final VoidCallback onTap;

  Color _accent(ColorScheme colors) {
    switch (update.severity) {
      case AlertSeverity.high:
        return colors.error;
      case AlertSeverity.moderate:
        return AppTheme.primaryCoral;
      case AlertSeverity.info:
        return AppTheme.secondaryTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _accent(colors);

    return Card(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Icon(Icons.shield_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            update.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${update.category} • ${update.dateLabel}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      update.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyGuideSheet extends StatelessWidget {
  const _EmergencyGuideSheet({required this.guide});

  final EmergencyGuide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${guide.category.label.toUpperCase()} • ${guide.responseTime.toUpperCase()}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppTheme.secondaryTeal,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              guide.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              guide.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (guide.prepItems.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Preparation items to pack',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryCoral,
                ),
              ),
              const SizedBox(height: 8),
              ...guide.prepItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 17,
                        color: AppTheme.primaryCoral,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'What to do',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.secondaryTeal,
              ),
            ),
            const SizedBox(height: 8),
            ...guide.steps.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppTheme.secondaryTeal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(step)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'What to avoid',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.error,
              ),
            ),
            const SizedBox(height: 8),
            ...guide.avoid.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: colors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyUpdateSheet extends StatelessWidget {
  const _SafetyUpdateSheet({required this.update});

  final SafetyUpdate update;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${update.category.toUpperCase()} • ${update.dateLabel.toUpperCase()}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.secondaryTeal,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            update.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            update.summary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.all(Radius.circular(14)),
            ),
            child: Text(
              update.recommendation,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
