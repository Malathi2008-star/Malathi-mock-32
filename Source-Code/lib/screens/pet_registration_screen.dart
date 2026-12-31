import 'package:material_ui/material_ui.dart';

import '../models/pet_content.dart';
import '../theme/app_theme.dart';
import '../widgets/pet_themed_background.dart';

class PetRegistrationScreen extends StatefulWidget {
  const PetRegistrationScreen({
    super.key,
    this.initialPet,
    this.onSaved,
  });

  final PetProfile? initialPet;
  final ValueChanged<PetProfile>? onSaved;

  @override
  State<PetRegistrationScreen> createState() => _PetRegistrationScreenState();
}

class _PetRegistrationScreenState extends State<PetRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _weightController;
  late final TextEditingController _colorController;
  late final TextEditingController _microchipController;
  late final TextEditingController _notesController;

  late PetSpecies _species;
  late PetGender _gender;
  late bool _isVaccinated;
  bool _hasAttemptedSubmit = false;

  bool get _isEditing => widget.initialPet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _ageController = TextEditingController(text: pet?.ageLabel ?? '');
    _weightController = TextEditingController(
      text: pet != null && pet.weightKg > 0 ? pet.weightKg.toString() : '',
    );
    _colorController = TextEditingController(text: pet?.color ?? '');
    _microchipController = TextEditingController(text: pet?.microchipId ?? '');
    _notesController = TextEditingController(text: pet?.notes ?? '');

    _species = pet?.species ?? PetSpecies.dog;
    _gender = pet?.gender ?? PetGender.male;
    _isVaccinated = pet?.isVaccinated ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _colorController.dispose();
    _microchipController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validatePetName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your pet\'s name.';
    }
    if (trimmed.length < 2) {
      return 'Pet name must be at least 2 characters.';
    }
    return null;
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  String? _validateWeight(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter weight in kg.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed <= 0 || parsed > 200) {
      return 'Enter a valid weight (0.1-200 kg).';
    }
    return null;
  }

  void _savePet() {
    FocusScope.of(context).unfocus();
    setState(() => _hasAttemptedSubmit = true);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final existing = widget.initialPet;
    final profile = PetProfile(
      id: existing?.id ?? 'pet_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      ageLabel: _ageController.text.trim(),
      weightKg: double.parse(_weightController.text.trim()),
      isVaccinated: _isVaccinated,
      gender: _gender,
      color: _colorController.text.trim(),
      microchipId: _microchipController.text.trim(),
      notes: _notesController.text.trim(),
    );

    if (widget.onSaved != null) {
      widget.onSaved!(profile);
      return;
    }

    Navigator.of(context).pop(profile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark
        ? const Color(0xFF211B18).withValues(alpha: 0.90)
        : Colors.white.withValues(alpha: 0.92);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Pet Profile' : 'Register a Pet'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: PetThemedBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _hasAttemptedSubmit
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryCoral.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(14),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.pets_rounded,
                                  color: AppTheme.primaryCoral,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isEditing
                                          ? 'Update pet details'
                                          : 'Basic pet details',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      'Keep health and emergency info ready.',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _SectionLabel(label: 'Identity'),
                          const SizedBox(height: 10),
                          TextFormField(
                            key: const Key('reg_pet_name_field'),
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: _validatePetName,
                            decoration: const InputDecoration(
                              labelText: 'Pet name *',
                              hintText: 'Luna',
                              prefixIcon: Icon(Icons.pets_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Species',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: PetSpecies.values.map((species) {
                              return ChoiceChip(
                                key: Key('species_chip_${species.name}'),
                                label: Text(species.label),
                                selected: _species == species,
                                onSelected: (_) =>
                                    setState(() => _species = species),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const Key('reg_pet_breed_field'),
                            controller: _breedController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                _validateRequired(value, 'the breed'),
                            decoration: const InputDecoration(
                              labelText: 'Breed *',
                              hintText: 'Beagle',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _SectionLabel(label: 'Physical details'),
                          const SizedBox(height: 10),
                          Text(
                            'Gender',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: PetGender.values.map((gender) {
                              return ChoiceChip(
                                key: Key('gender_chip_${gender.name}'),
                                label: Text(gender.label),
                                selected: _gender == gender,
                                onSelected: (_) =>
                                    setState(() => _gender = gender),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  key: const Key('reg_pet_age_field'),
                                  controller: _ageController,
                                  textInputAction: TextInputAction.next,
                                  validator: (value) =>
                                      _validateRequired(value, 'age'),
                                  decoration: const InputDecoration(
                                    labelText: 'Age *',
                                    hintText: '2 yrs',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  key: const Key('reg_pet_weight_field'),
                                  controller: _weightController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textInputAction: TextInputAction.next,
                                  validator: _validateWeight,
                                  decoration: const InputDecoration(
                                    labelText: 'Weight (kg) *',
                                    hintText: '10.5',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const Key('reg_pet_color_field'),
                            controller: _colorController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Coat / color (optional)',
                              hintText: 'Golden & white',
                              prefixIcon: Icon(Icons.palette_outlined),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _SectionLabel(label: 'Health & identification'),
                          const SizedBox(height: 10),
                          TextFormField(
                            key: const Key('reg_pet_microchip_field'),
                            controller: _microchipController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Microchip ID (optional)',
                              hintText: 'MC-900112233',
                              prefixIcon: Icon(Icons.qr_code_2_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const Key('reg_pet_notes_field'),
                            controller: _notesController,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Allergies or care notes (optional)',
                              hintText: 'e.g., Grain-free diet, friendly with kids',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            key: const Key('reg_pet_vaccinated_switch'),
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Vaccinations up to date'),
                            subtitle: const Text(
                              'Helps track wellness readiness on your dashboard',
                            ),
                            value: _isVaccinated,
                            onChanged: (value) =>
                                setState(() => _isVaccinated = value),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            key: const Key('save_pet_profile_button'),
                            onPressed: _savePet,
                            icon: Icon(
                              _isEditing
                                  ? Icons.check_rounded
                                  : Icons.add_rounded,
                            ),
                            label: Text(
                              _isEditing ? 'Update Pet' : 'Register Pet',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppTheme.secondaryTeal,
        letterSpacing: 1.0,
      ),
    );
  }
}
