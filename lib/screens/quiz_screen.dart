import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../models/question.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  List<Question>? _questions;
  Map<int, String> _answers = {};
  bool _loading = true;
  Map<String, dynamic>? _result;
  int _currentIndex = 0;

  final _categories = const [
    {'id': null, 'name': 'Random'},
    {'id': 9, 'name': 'General Knowledge'},
    {'id': 17, 'name': 'Science & Nature'},
    {'id': 23, 'name': 'History'},
    {'id': 22, 'name': 'Geography'},
    {'id': 11, 'name': 'Entertainment'},
    {'id': 21, 'name': 'Sports'},
    {'id': 27, 'name': 'Animals'},
  ];
  int? _selectedCategory;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.05, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fetchQuestions();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _fetchQuestions() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.fetchQuestions(
        amount: 5,
        categoryId: _selectedCategory,
      );
      final questions = data
          .asMap()
          .entries
          .map((e) => Question.fromTriviaMap(e.value, e.key + 1))
          .toList();
      if (mounted) {
        setState(() {
          _questions = questions;
          _answers = {};
          _result = null;
          _currentIndex = 0;
          _loading = false;
        });
        _slideController.forward(from: 0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  void _nextQuestion() {
    if (_currentIndex < (_questions?.length ?? 1) - 1) {
      setState(() => _currentIndex++);
      _slideController.forward(from: 0);
    }
  }

  void _prevQuestion() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _slideController.forward(from: 0);
    }
  }

  Future<void> _submit() async {
    if (_questions == null || _answers.length < _questions!.length) return;

    int correct = 0;
    for (final q in _questions!) {
      if (_answers[q.id] == q.correctAnswer) correct++;
    }
    final total = _questions!.length;
    final percentage = (correct / total * 100).round();
    final passed = percentage >= 60;

    await _saveHistory({
      'score': correct, 'total': total, 'percentage': percentage, 'passed': passed,
    });

    if (mounted) {
      setState(() => _result = {
        'score': correct, 'total': total, 'percentage': percentage, 'passed': passed,
      });
    }
  }

  Future<void> _saveHistory(Map<String, dynamic> result) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getString('quiz_history');
    final list = history != null
        ? (jsonDecode(history) as List).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
    list.insert(0, {...result, 'createdAt': DateTime.now().toIso8601String()});
    await prefs.setString('quiz_history', jsonEncode(list));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        actions: [
          PopupMenuButton<int?>(
            icon: const Icon(Icons.category),
            tooltip: 'Category',
            onSelected: (v) { _selectedCategory = v; _fetchQuestions(); },
            itemBuilder: (_) => _categories.map((c) => PopupMenuItem<int?>(
              value: c['id'] as int?,
              child: Text(c['name'] as String),
            )).toList(),
          ),
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _fetchQuestions),
        ],
      ),
      body: _buildBody(theme, cs),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme cs) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: cs.primary),
            const SizedBox(height: 16),
            Text('Loading questions...', style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }

    if (_questions == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: cs.error),
            const SizedBox(height: 16),
            Text('Failed to load questions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _fetchQuestions,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_result != null) return _buildResult(theme, cs);

    final q = _questions![_currentIndex];
    final answeredCount = _answers.length;
    final total = _questions!.length;

    return Column(
      children: [
        _buildProgressBar(cs, answeredCount, total),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuestionInfo(theme, cs, q),
                const SizedBox(height: 16),
                SlideTransition(
                  position: _slideAnimation,
                  child: _buildOptions(theme, cs, q),
                ),
              ],
            ),
          ),
        ),
        _buildBottomBar(cs, answeredCount, total),
      ],
    );
  }

  Widget _buildProgressBar(ColorScheme cs, int answered, int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          Text('$answered/$total', style: TextStyle(
            fontWeight: FontWeight.w600, color: cs.primary, fontSize: 13,
          )),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: answered / total,
                minHeight: 6,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(cs.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionInfo(ThemeData theme, ColorScheme cs, Question q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('Question ${_currentIndex + 1} of ${_questions!.length}', style: TextStyle(
            color: cs.onPrimaryContainer, fontWeight: FontWeight.w600, fontSize: 13,
          )),
        ),
        const SizedBox(height: 16),
        Text(q.category, style: theme.textTheme.labelMedium?.copyWith(
          color: cs.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        )),
        const SizedBox(height: 8),
        Text(q.question, style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.3,
        )),
      ],
    );
  }

  Widget _buildOptions(ThemeData theme, ColorScheme cs, Question q) {
    return Column(
      children: q.options.map((opt) {
        final selected = _answers[q.id] == opt;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            borderRadius: BorderRadius.circular(14),
            color: selected ? cs.primaryContainer : cs.surfaceContainerLow,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() {
                _answers[q.id] = opt;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? cs.primary : Colors.transparent,
                        border: Border.all(
                          color: selected ? cs.primary : cs.outline,
                          width: 2,
                        ),
                      ),
                      child: selected
                          ? Icon(Icons.check, size: 16, color: cs.onPrimary)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(opt, style: TextStyle(
                        fontSize: 15,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? cs.onPrimaryContainer : cs.onSurface,
                      )),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar(ColorScheme cs, int answered, int total) {
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == _questions!.length - 1;
    final allAnswered = answered >= total;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: cs.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (!isFirst)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _prevQuestion,
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: const Text('Previous'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          if (!isFirst) const SizedBox(width: 12),
          Expanded(
            child: isLast
                ? FilledButton.icon(
                    onPressed: allAnswered ? _submit : null,
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: const Text('Submit'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  )
                : FilledButton.icon(
                    onPressed: _answers[_questions![_currentIndex].id] == null ? null : _nextQuestion,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(ThemeData theme, ColorScheme cs) {
    final score = _result!['score'] as int;
    final total = _result!['total'] as int;
    final pct = _result!['percentage'] as int;
    final passed = _result!['passed'] as bool;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: passed ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
            ),
            child: Center(
              child: passed
                  ? Icon(Icons.emoji_events_rounded, size: 64, color: Colors.amber.shade600)
                  : Icon(Icons.replay_rounded, size: 64, color: Colors.grey.shade400),
            ),
          ),
          const SizedBox(height: 24),
          Text('$pct%', style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: passed ? Colors.green.shade600 : Colors.red.shade400,
          )),
          const SizedBox(height: 4),
          Text('$score / $total correct', style: theme.textTheme.titleMedium?.copyWith(
            color: cs.onSurfaceVariant,
          )),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: passed ? Colors.green.withValues(alpha: 0.08) : Colors.red.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              passed ? 'Passed!' : 'Try Again',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: passed ? Colors.green.shade700 : Colors.red.shade400,
              ),
            ),
          ),
          const SizedBox(height: 32),
          ..._questions!.map((q) {
            final userAns = _answers[q.id] ?? '';
            final isCorrect = userAns == q.correctAnswer;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.question, style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          size: 18,
                          color: isCorrect ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text('Your answer: $userAns', style: TextStyle(
                          color: isCorrect ? Colors.green.shade700 : Colors.red.shade400,
                          fontWeight: FontWeight.w500,
                        )),
                      ],
                    ),
                    if (!isCorrect) ...[
                      const SizedBox(height: 4),
                      Text('Correct: ${q.correctAnswer}', style: TextStyle(
                        color: Colors.green.shade600,
                        fontWeight: FontWeight.w500,
                      )),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _fetchQuestions,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('New Quiz'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
