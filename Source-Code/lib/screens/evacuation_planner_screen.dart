import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/evacuation_plan.dart';
import '../models/pet_content.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

class EvacuationPlannerScreen extends StatefulWidget {
  const EvacuationPlannerScreen({
    super.key,
    required this.pets,
    required this.onSavePlan,
    this.initialPlan,
    this.ownerName = '',
  });

  final List<PetProfile> pets;
  final EvacuationPlan? initialPlan;
  final String ownerName;
  final Future<EvacuationPlan> Function(EvacuationPlan plan) onSavePlan;

  @override
  State<EvacuationPlannerScreen> createState() =>
      _EvacuationPlannerScreenState();
}

class _EvacuationPlannerScreenState extends State<EvacuationPlannerScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _primaryShelterController;
  late final TextEditingController _backupShelterController;
  late final TextEditingController _meetingPointController;
  late final TextEditingController _vetClinicController;
  late final TextEditingController _vetPhoneController;
  late final TextEditingController _backupContactNameController;
  late final TextEditingController _backupContactPhoneController;
  late final TextEditingController _routeController;
  late final TextEditingController _carrierLocationController;
  late final TextEditingController _notesController;

  late EvacuationPlan _currentPlan;
  bool _isSaving = false;
  bool _hasAttemptedSave = false;

  @override
  void initState() {
    super.initState();
    _currentPlan = widget.initialPlan ?? const EvacuationPlan();
    _primaryShelterController =
        TextEditingController(text: _currentPlan.primaryShelter);
    _backupShelterController =
        TextEditingController(text: _currentPlan.backupShelter);
    _meetingPointController =
        TextEditingController(text: _currentPlan.meetingPoint);
    _vetClinicController =
        TextEditingController(text: _currentPlan.vetClinicName);
    _vetPhoneController = TextEditingController(text: _currentPlan.vetPhone);
    _backupContactNameController =
        TextEditingController(text: _currentPlan.backupContactName);
    _backupContactPhoneController =
        TextEditingController(text: _currentPlan.backupContactPhone);
    _routeController = TextEditingController(text: _currentPlan.primaryRoute);
    _carrierLocationController =
        TextEditingController(text: _currentPlan.carrierLocation);
    _notesController = TextEditingController(text: _currentPlan.notes);
  }

  @override
  void dispose() {
    _primaryShelterController.dispose();
    _backupShelterController.dispose();
    _meetingPointController.dispose();
    _vetClinicController.dispose();
    _vetPhoneController.dispose();
    _backupContactNameController.dispose();
    _backupContactPhoneController.dispose();
    _routeController.dispose();
    _carrierLocationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  EvacuationPlan _buildPlanFromFields() {
    return _currentPlan.copyWith(
      primaryShelter: _primaryShelterController.text.trim(),
      backupShelter: _backupShelterController.text.trim(),
      meetingPoint: _meetingPointController.text.trim(),
      vetClinicName: _vetClinicController.text.trim(),
      vetPhone: _vetPhoneController.text.trim(),
      backupContactName: _backupContactNameController.text.trim(),
      backupContactPhone: _backupContactPhoneController.text.trim(),
      primaryRoute: _routeController.text.trim(),
      carrierLocation: _carrierLocationController.text.trim(),
      notes: _notesController.text.trim(),
    );
  }

  String? _validateOptionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return Validators.validateMobileNumber(trimmed);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _hasAttemptedSave = true);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final draft = _buildPlanFromFields();
    setState(() => _isSaving = true);
    final saved = await widget.onSavePlan(draft);
    if (!mounted) {
      return;
    }
    setState(() {
      _currentPlan = saved;
      _isSaving = false;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Evacuation plan saved.')),
      );
  }

  String _formatPlanSummary(EvacuationPlan plan) {
    final buffer = StringBuffer()..writeln('PETREADY EVACUATION PLAN');
    if (widget.ownerName.trim().isNotEmpty) {
      buffer.writeln('Household: ${widget.ownerName.trim()}');
    }
    buffer.writeln('');
    buffer.writeln('PETS TO EVACUATE (${widget.pets.length}):');
    if (widget.pets.isEmpty) {
      buffer.writeln('- None registered yet');
    } else {
      for (final pet in widget.pets) {
        final chip = pet.microchipId.trim().isNotEmpty
            ? ' | Chip: ${pet.microchipId.trim()}'
            : '';
        buffer.writeln(
          '- ${pet.name} (${pet.species.label}, ${pet.breed}, ${pet.ageLabel})$chip',
        );
      }
    }
    buffer
      ..writeln('')
      ..writeln('SAFE DESTINATIONS:')
      ..writeln(
        '- Primary shelter: ${plan.primaryShelter.isEmpty ? 'Not set' : plan.primaryShelter}',
      )
      ..writeln(
        '- Backup shelter: ${plan.backupShelter.isEmpty ? 'Not set' : plan.backupShelter}',
      )
      ..writeln(
        '- Meeting point: ${plan.meetingPoint.isEmpty ? 'Not set' : plan.meetingPoint}',
      )
      ..writeln('')
      ..writeln('EMERGENCY CONTACTS:')
      ..writeln(
        '- 24/7 Vet: ${plan.vetClinicName.isEmpty ? 'Not set' : plan.vetClinicName} ${plan.vetPhone}',
      )
      ..writeln(
        '- Backup neighbor: ${plan.backupContactName.isEmpty ? 'Not set' : plan.backupContactName} ${plan.backupContactPhone}',
      )
      ..writeln('')
      ..writeln('EXIT & LOGISTICS:')
      ..writeln(
        '- Primary route: ${plan.primaryRoute.isEmpty ? 'Not set' : plan.primaryRoute}',
      )
      ..writeln(
        '- Carrier & go-bag location: ${plan.carrierLocation.isEmpty ? 'Not set' : plan.carrierLocation}',
      );
    if (plan.notes.isNotEmpty) {
      buffer
        ..writeln('')
        ..writeln('SPECIAL NOTES:')
        ..writeln(plan.notes);
    }
    return buffer.toString().trim();
  }

  Future<void> _openSummarySheet() async {
    final summary = _formatPlanSummary(_buildPlanFromFields());
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Shareable Evacuation Card',
                  style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Copy and share this plan with family members or a trusted neighbor.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                        color: Theme.of(sheetContext)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.6),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                  ),
                  child: SelectableText(
                    summary,
                    key: const Key('evac_summary_text'),
                    style: const TextStyle(fontSize: 13, height: 1.45),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('copy_evac_summary_button'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: summary));
                    if (!sheetContext.mounted) {
                      return;
                    }
                    Navigator.of(sheetContext).pop();
                    if (!mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Evacuation plan copied to clipboard.'),
                        ),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy summary'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _updatedLabel() {
    if (_currentPlan.updatedAtIso.isEmpty) {
      return 'Not saved yet';
    }
    final parsed = DateTime.tryParse(_currentPlan.updatedAtIso)?.toLocal();
    if (parsed == null) {
      return 'Saved locally';
    }
    final month = parsed.month.toString().padLeft(2, '0');
    final day = parsed.day.toString().padLeft(2, '0');
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return 'Updated ${parsed.year}-$month-$day $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final livePlan = _buildPlanFromFields();
    final completed = livePlan.completedCoreFields;
    final total = EvacuationPlan.totalCoreFields;
    final progress = livePlan.readinessProgress;
    final percent = (progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Planner'),
        actions: [
          IconButton(
            key: const Key('share_evac_plan_button'),
            tooltip: 'View & copy summary',
            onPressed: _openSummarySheet,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _hasAttemptedSave
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryCoral, Color(0xFFC8553D)],
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(22)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'EVACUATION READINESS',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(999)),
                          ),
                          child: Text(
                            '$percent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completed of $total plan details ready',
                      key: const Key('evac_progress_label'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(999)),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _updatedLabel(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.90),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _PlannerSectionHeader(
                icon: Icons.pets_rounded,
                title: 'Pets covered (${widget.pets.length})',
              ),
              const SizedBox(height: 8),
              if (widget.pets.isEmpty)
                Card(
                  color: colors.surfaceContainerLow,
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'No pets registered yet. Add pets on the Pets tab to include them in your evacuation card.',
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.pets.map((pet) {
                    return Chip(
                      avatar: const Icon(Icons.pets_rounded, size: 16),
                      label: Text('${pet.name} • ${pet.species.label}'),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 20),
              const _PlannerSectionHeader(
                icon: Icons.home_work_outlined,
                title: 'Safe destinations',
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('evac_primary_shelter_field'),
                controller: _primaryShelterController,
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a primary pet-friendly shelter or address.';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Primary pet-friendly shelter *',
                  hintText: 'GreenPark Pet-Friendly Hotel, Main Rd',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_backup_shelter_field'),
                controller: _backupShelterController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Backup shelter or relative',
                  hintText: 'Sister\'s home, Hillview Colony',
                  prefixIcon: Icon(Icons.alt_route_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_meeting_point_field'),
                controller: _meetingPointController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Family outdoor meeting point',
                  hintText: 'Community park gate',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
              ),
              const SizedBox(height: 20),
              const _PlannerSectionHeader(
                icon: Icons.contact_phone_outlined,
                title: 'Emergency contacts',
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('evac_vet_clinic_field'),
                controller: _vetClinicController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: '24/7 emergency vet clinic',
                  hintText: 'City Animal Emergency Hospital',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_vet_phone_field'),
                controller: _vetPhoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                validator: _validateOptionalPhone,
                decoration: const InputDecoration(
                  labelText: 'Vet clinic phone',
                  hintText: '+91 98765 11111',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_backup_contact_name_field'),
                controller: _backupContactNameController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Trusted neighbor / backup contact',
                  hintText: 'Arun (next door)',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_backup_contact_phone_field'),
                controller: _backupContactPhoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                validator: _validateOptionalPhone,
                decoration: const InputDecoration(
                  labelText: 'Backup contact phone',
                  hintText: '+91 98765 22222',
                  prefixIcon: Icon(Icons.call_outlined),
                ),
              ),
              const SizedBox(height: 20),
              const _PlannerSectionHeader(
                icon: Icons.directions_car_outlined,
                title: 'Exit route & logistics',
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('evac_route_field'),
                controller: _routeController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Primary evacuation route',
                  hintText: 'NH-544 East via Bypass Rd',
                  prefixIcon: Icon(Icons.map_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_carrier_location_field'),
                controller: _carrierLocationController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Carrier & go-bag location',
                  hintText: 'Hallway closet beside front door',
                  prefixIcon: Icon(Icons.luggage_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('evac_notes_field'),
                controller: _notesController,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Special notes (optional)',
                  hintText: 'e.g., Milo hides under bed; keep calm towel inside carrier',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const Key('save_evac_plan_button'),
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save evacuation plan'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _openSummarySheet,
                icon: const Icon(Icons.copy_all_outlined),
                label: const Text('Preview shareable card'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlannerSectionHeader extends StatelessWidget {
  const _PlannerSectionHeader({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.secondaryTeal),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppTheme.secondaryTeal,
            letterSpacing: 0.9,
          ),
        ),
      ],
    );
  }
}
