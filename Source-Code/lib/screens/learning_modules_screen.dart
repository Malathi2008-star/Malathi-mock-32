import 'package:material_ui/material_ui.dart';

import '../models/learning_module.dart';
import '../theme/app_theme.dart';

class LearningModulesScreen extends StatefulWidget {
  const LearningModulesScreen({
    super.key,
    required this.initialCompletedLessonIds,
    required this.initialQuizScores,
    required this.onToggleLesson,
    required this.onSaveQuizScore,
  });

  final Set<String> initialCompletedLessonIds;
  final Map<String, int> initialQuizScores;
  final Future<Set<String>> Function(String lessonId) onToggleLesson;
  final Future<Map<String, int>> Function(String moduleId, int score)
      onSaveQuizScore;

  @override
  State<LearningModulesScreen> createState() => _LearningModulesScreenState();
}

class _LearningModulesScreenState extends State<LearningModulesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _completedLessonIds;
  late Map<String, int> _quizScores;
  LearningDifficulty? _difficultyFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _completedLessonIds = Set<String>.from(widget.initialCompletedLessonIds);
    _quizScores = Map<String, int>.from(widget.initialQuizScores);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _completedModulesCount => PetSafetyLearningContent.modules
      .where((m) => m.isCompleted(_completedLessonIds))
      .length;

  int get _totalLessonsCount => PetSafetyLearningContent.modules
      .fold<int>(0, (sum, m) => sum + m.lessons.length);

  int get _completedLessonsTotal => PetSafetyLearningContent.modules
      .fold<int>(0, (sum, m) => sum + m.completedLessonsCount(_completedLessonIds));

  List<LearningModule> get _filteredModules {
    final query = _searchQuery.trim().toLowerCase();
    return PetSafetyLearningContent.modules.where((module) {
      if (_difficultyFilter != null && module.difficulty != _difficultyFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return module.title.toLowerCase().contains(query) ||
          module.summary.toLowerCase().contains(query) ||
          module.category.toLowerCase().contains(query) ||
          module.lessons.any((l) => l.title.toLowerCase().contains(query));
    }).toList();
  }

  Color _colorForDifficulty(LearningDifficulty difficulty, ColorScheme colors) {
    switch (difficulty) {
      case LearningDifficulty.beginner:
        return AppTheme.secondaryTeal;
      case LearningDifficulty.essential:
        return AppTheme.primaryCoral;
      case LearningDifficulty.advanced:
        return const Color(0xFF4F46E5);
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'First Aid':
        return Icons.healing_rounded;
      case 'Weather Safety':
        return Icons.wb_sunny_rounded;
      case 'Home Safety':
        return Icons.home_outlined;
      case 'Disaster Prep':
        return Icons.luggage_rounded;
      case 'Recovery':
        return Icons.favorite_border_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  Future<void> _openModule(LearningModule module) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => LearningModuleDetailScreen(
          module: module,
          initialCompletedLessonIds: _completedLessonIds,
          initialBestScore: _quizScores[module.id],
          onToggleLesson: (lessonId) async {
            final updated = await widget.onToggleLesson(lessonId);
            if (mounted) {
              setState(() => _completedLessonIds = Set<String>.from(updated));
            }
            return updated;
          },
          onSaveQuizScore: (score) async {
            final updated = await widget.onSaveQuizScore(module.id, score);
            if (mounted) {
              setState(() => _quizScores = Map<String, int>.from(updated));
            }
            return updated[module.id] ?? score;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totalModules = PetSafetyLearningContent.modules.length;
    final totalLessons = _totalLessonsCount;
    final doneLessons = _completedLessonsTotal;
    final overallProgress =
        totalLessons == 0 ? 0.0 : doneLessons / totalLessons;
    final percent = (overallProgress * 100).round();
    final filtered = _filteredModules;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Learning Modules'),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('learning_modules_list'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4F46E5), Color(0xFF3730A3)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'PET SAFETY ACADEMY',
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
                          color: Colors.white.withValues(alpha: 0.20),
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
                    '$_completedModulesCount of $totalModules modules completed',
                    key: const Key('learning_summary_headline'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(999)),
                    child: LinearProgressIndicator(
                      value: overallProgress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.24),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$doneLessons/$totalLessons lessons done • ${_quizScores.length}/$totalModules quizzes taken',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('learning_search_field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search modules or lesson topics',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  key: const Key('learning_filter_all'),
                  label: const Text('All'),
                  selected: _difficultyFilter == null,
                  onSelected: (_) => setState(() => _difficultyFilter = null),
                ),
                ...LearningDifficulty.values.map(
                  (difficulty) => ChoiceChip(
                    key: Key('learning_filter_${difficulty.name}'),
                    label: Text(difficulty.label),
                    selected: _difficultyFilter == difficulty,
                    onSelected: (_) => setState(
                      () => _difficultyFilter =
                          _difficultyFilter == difficulty ? null : difficulty,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Card(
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
                      const SizedBox(height: 8),
                      const Text(
                        'No matching learning modules',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _difficultyFilter = null;
                          });
                        },
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map((module) {
                final accent = _colorForDifficulty(module.difficulty, colors);
                final done = module.completedLessonsCount(_completedLessonIds);
                final total = module.lessons.length;
                final isDone = module.isCompleted(_completedLessonIds);
                final bestScore = _quizScores[module.id];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    key: Key('module_card_${module.id}'),
                    color: colors.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openModule(module),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(14),
                                    ),
                                  ),
                                  child: Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : _iconForCategory(module.category),
                                    color: isDone
                                        ? AppTheme.secondaryTeal
                                        : accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        module.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        module.summary,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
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
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _ModulePill(
                                  label: module.difficulty.label,
                                  color: accent,
                                ),
                                _ModulePill(
                                  label: module.durationLabel,
                                  color: AppTheme.secondaryTeal,
                                ),
                                _ModulePill(
                                  label: '$done/$total lessons',
                                  color: colors.primary,
                                ),
                                if (bestScore != null)
                                  _ModulePill(
                                    label: 'Quiz $bestScore/${module.quiz.length}',
                                    color: AppTheme.secondaryTeal,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(999)),
                              child: LinearProgressIndicator(
                                value: module.progressFor(_completedLessonIds),
                                minHeight: 6,
                                backgroundColor: colors.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDone ? AppTheme.secondaryTeal : accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class LearningModuleDetailScreen extends StatefulWidget {
  const LearningModuleDetailScreen({
    super.key,
    required this.module,
    required this.initialCompletedLessonIds,
    required this.onToggleLesson,
    required this.onSaveQuizScore,
    this.initialBestScore,
  });

  final LearningModule module;
  final Set<String> initialCompletedLessonIds;
  final int? initialBestScore;
  final Future<Set<String>> Function(String lessonId) onToggleLesson;
  final Future<int> Function(int score) onSaveQuizScore;

  @override
  State<LearningModuleDetailScreen> createState() =>
      _LearningModuleDetailScreenState();
}

class _LearningModuleDetailScreenState
    extends State<LearningModuleDetailScreen> {
  late Set<String> _completedLessonIds;
  int? _bestScore;

  @override
  void initState() {
    super.initState();
    _completedLessonIds = Set<String>.from(widget.initialCompletedLessonIds);
    _bestScore = widget.initialBestScore;
  }

  Future<void> _toggleLesson(String lessonId) async {
    final updated = await widget.onToggleLesson(lessonId);
    if (!mounted) {
      return;
    }
    setState(() => _completedLessonIds = Set<String>.from(updated));
  }

  Future<void> _openQuiz() async {
    final score = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ModuleQuizSheet(module: widget.module),
    );
    if (score == null || !mounted) {
      return;
    }
    final best = await widget.onSaveQuizScore(score);
    if (!mounted) {
      return;
    }
    setState(() => _bestScore = best);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Quiz score: $score/${widget.module.quiz.length} (Best: $best/${widget.module.quiz.length})',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final module = widget.module;
    final done = module.completedLessonsCount(_completedLessonIds);

    return Scaffold(
      appBar: AppBar(
        title: Text(module.category),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              module.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              module.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _ModulePill(
                  label: module.difficulty.label,
                  color: AppTheme.primaryCoral,
                ),
                _ModulePill(
                  label: module.durationLabel,
                  color: AppTheme.secondaryTeal,
                ),
                _ModulePill(
                  label: '$done/${module.lessons.length} completed',
                  color: colors.primary,
                ),
                if (_bestScore != null)
                  _ModulePill(
                    label: 'Best Quiz: $_bestScore/${module.quiz.length}',
                    color: AppTheme.secondaryTeal,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            ...module.lessons.asMap().entries.map((entry) {
              final index = entry.key;
              final lesson = entry.value;
              final isDone = _completedLessonIds.contains(lesson.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              key: Key('lesson_checkbox_${lesson.id}'),
                              value: isDone,
                              onChanged: (_) => _toggleLesson(lesson.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lesson ${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.secondaryTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lesson.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    lesson.content,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondaryTeal.withValues(
                                        alpha: 0.10,
                                      ),
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      'Key takeaway: ${lesson.keyTakeaway}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.secondaryTeal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('take_quiz_button'),
              onPressed: _openQuiz,
              icon: const Icon(Icons.quiz_outlined),
              label: Text(
                _bestScore == null
                    ? 'Take Quick Quiz (${module.quiz.length} questions)'
                    : 'Retake Quick Quiz',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleQuizSheet extends StatefulWidget {
  const _ModuleQuizSheet({required this.module});

  final LearningModule module;

  @override
  State<_ModuleQuizSheet> createState() => _ModuleQuizSheetState();
}

class _ModuleQuizSheetState extends State<_ModuleQuizSheet> {
  final Map<int, int> _selectedAnswers = <int, int>{};
  bool _submitted = false;

  int get _score {
    var count = 0;
    for (var i = 0; i < widget.module.quiz.length; i++) {
      if (_selectedAnswers[i] == widget.module.quiz[i].correctIndex) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final questions = widget.module.quiz;
    final allAnswered = _selectedAnswers.length == questions.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick Check: ${widget.module.title}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            ...questions.asMap().entries.map((entry) {
              final qIndex = entry.key;
              final q = entry.value;
              final selected = _selectedAnswers[qIndex];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${qIndex + 1}. ${q.question}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...q.options.asMap().entries.map((optEntry) {
                      final oIndex = optEntry.key;
                      final option = optEntry.value;
                      final isChosen = selected == oIndex;
                      final isCorrect = oIndex == q.correctIndex;

                      Color? borderColor;
                      if (_submitted) {
                        if (isCorrect) {
                          borderColor = AppTheme.secondaryTeal;
                        } else if (isChosen) {
                          borderColor = colors.error;
                        }
                      } else if (isChosen) {
                        borderColor = AppTheme.primaryCoral;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: OutlinedButton(
                          key: Key('quiz_q${qIndex}_opt$oIndex'),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            side: BorderSide(
                              color: borderColor ?? colors.outlineVariant,
                              width: borderColor != null ? 1.8 : 1.0,
                            ),
                          ),
                          onPressed: _submitted
                              ? null
                              : () {
                                  setState(
                                    () => _selectedAnswers[qIndex] = oIndex,
                                  );
                                },
                          child: Text(option),
                        ),
                      );
                    }),
                    if (_submitted) ...[
                      const SizedBox(height: 4),
                      Text(
                        q.explanation,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected == q.correctIndex
                              ? AppTheme.secondaryTeal
                              : colors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            if (!_submitted)
              FilledButton(
                key: const Key('submit_quiz_button'),
                onPressed: allAnswered
                    ? () => setState(() => _submitted = true)
                    : null,
                child: const Text('Submit quiz'),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryTeal.withValues(alpha: 0.12),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                ),
                child: Text(
                  'You scored $_score out of ${questions.length}!',
                  key: const Key('quiz_result_text'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.secondaryTeal,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('save_quiz_score_button'),
                onPressed: () => Navigator.of(context).pop(_score),
                child: const Text('Save score & finish'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModulePill extends StatelessWidget {
  const _ModulePill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
