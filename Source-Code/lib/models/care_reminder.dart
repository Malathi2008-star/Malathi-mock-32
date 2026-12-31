enum ReminderCategory {
  vaccination('Vaccination'),
  medication('Medication'),
  safetyCheck('Safety Check'),
  emergencyKit('Go-Bag Kit'),
  vetVisit('Vet Visit');

  const ReminderCategory(this.label);

  final String label;

  static ReminderCategory fromName(String? value) {
    for (final category in ReminderCategory.values) {
      if (category.name == value) {
        return category;
      }
    }
    return ReminderCategory.safetyCheck;
  }
}

enum ReminderFrequency {
  once('One-time'),
  monthly('Monthly'),
  quarterly('Quarterly'),
  yearly('Yearly');

  const ReminderFrequency(this.label);

  final String label;

  static ReminderFrequency fromName(String? value) {
    for (final freq in ReminderFrequency.values) {
      if (freq.name == value) {
        return freq;
      }
    }
    return ReminderFrequency.once;
  }
}

class CareReminder {
  const CareReminder({
    required this.id,
    required this.title,
    required this.category,
    required this.dueDate,
    this.petId = '',
    this.frequency = ReminderFrequency.once,
    this.notes = '',
    this.isCompleted = false,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final ReminderCategory category;
  final String dueDate; // YYYY-MM-DD
  final String petId;
  final ReminderFrequency frequency;
  final String notes;
  final bool isCompleted;
  final bool isCustom;

  bool isOverdue(DateTime referenceDate) {
    if (isCompleted) {
      return false;
    }
    final parsed = DateTime.tryParse(dueDate.trim());
    if (parsed == null) {
      return false;
    }
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final due = DateTime(parsed.year, parsed.month, parsed.day);
    return due.isBefore(today);
  }

  CareReminder copyWith({
    String? id,
    String? title,
    ReminderCategory? category,
    String? dueDate,
    String? petId,
    ReminderFrequency? frequency,
    String? notes,
    bool? isCompleted,
    bool? isCustom,
  }) {
    return CareReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      petId: petId ?? this.petId,
      frequency: frequency ?? this.frequency,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'dueDate': dueDate,
      'petId': petId,
      'frequency': frequency.name,
      'notes': notes,
      'isCompleted': isCompleted,
      'isCustom': isCustom,
    };
  }

  factory CareReminder.fromJson(Map<String, dynamic> json) {
    return CareReminder(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: ReminderCategory.fromName(json['category'] as String?),
      dueDate: json['dueDate'] as String? ?? '',
      petId: json['petId'] as String? ?? '',
      frequency: ReminderFrequency.fromName(json['frequency'] as String?),
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}

abstract final class CareReminderDefaults {
  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static List<CareReminder> starterReminders({DateTime? now}) {
    final base = now ?? DateTime.now();
    return <CareReminder>[
      CareReminder(
        id: 'rem_rabies_review',
        title: 'Annual Rabies Booster Check',
        category: ReminderCategory.vaccination,
        dueDate: _formatDate(base.add(const Duration(days: 14))),
        frequency: ReminderFrequency.yearly,
        notes: 'Confirm vaccine booklet dates and book vet slot if due.',
      ),
      CareReminder(
        id: 'rem_flea_tick',
        title: 'Monthly Tick & Flea Preventive',
        category: ReminderCategory.medication,
        dueDate: _formatDate(base.add(const Duration(days: 5))),
        frequency: ReminderFrequency.monthly,
        notes: 'Apply vet-approved dose and check ears and paws after walks.',
      ),
      CareReminder(
        id: 'rem_gobag_expiry',
        title: 'Quarterly Go-Bag Food & Water Check',
        category: ReminderCategory.emergencyKit,
        dueDate: _formatDate(base.add(const Duration(days: 30))),
        frequency: ReminderFrequency.quarterly,
        notes: 'Rotate sealed pet food, bottled water, and backup medicines.',
      ),
      CareReminder(
        id: 'rem_collar_id',
        title: 'Collar Fit & ID Tag Safety Check',
        category: ReminderCategory.safetyCheck,
        dueDate: _formatDate(base.add(const Duration(days: 7))),
        frequency: ReminderFrequency.monthly,
        notes: 'Verify phone number engraving is readable and collar is snug.',
      ),
    ];
  }
}
