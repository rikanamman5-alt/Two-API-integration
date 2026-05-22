import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('quiz_history');
      if (mounted) {
        setState(() {
          _history = data != null
              ? (jsonDecode(data) as List).cast<Map<String, dynamic>>()
              : [];
        });
      }
    } catch (_) {
      if (mounted) setState(() => _history = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all quiz history?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('quiz_history');
    if (mounted) setState(() => _history = []);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('History cleared')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz History'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: _clearHistory,
              tooltip: 'Clear history',
            ),
        ],
      ),
      body: _buildBody(theme, cs),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme cs) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.history_rounded, size: 40, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Text('No quizzes taken yet', style: theme.textTheme.titleMedium?.copyWith(
              color: cs.onSurfaceVariant,
            )),
            const SizedBox(height: 4),
            Text('Complete a quiz to see your results here', style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            )),
          ],
        ),
      );
    }

    final best = _history.reduce((a, b) =>
      (a['percentage'] as int? ?? 0) > (b['percentage'] as int? ?? 0) ? a : b);
    final recent = _history.isNotEmpty ? _history.first['createdAt'] as String? ?? '' : '';
    final recentDate = recent.length >= 10 ? recent.substring(0, 10) : recent;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildStatsCard(theme, cs, best, recentDate),
        const SizedBox(height: 24),
        Text('Previous Results', style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 12),
        ..._history.asMap().entries.map((entry) =>
          _HistoryItem(index: entry.key + 1, data: entry.value, cs: cs, theme: theme),
        ),
      ],
    );
  }

  Widget _buildStatsCard(ThemeData theme, ColorScheme cs, Map<String, dynamic> best, String recentDate) {
    final avg = _history.isEmpty
        ? 0
        : _history.fold(0, (sum, h) => sum + (h['percentage'] as int? ?? 0)) ~/ _history.length;
    final totalQuizzes = _history.length;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics_rounded, color: cs.primary),
                const SizedBox(width: 8),
                Text('Statistics', style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _StatTile(label: 'Quizzes', value: '$totalQuizzes', cs: cs),
                _StatTile(label: 'Average', value: '$avg%', cs: cs),
                _StatTile(
                  label: 'Best',
                  value: '${best['percentage']}%',
                  cs: cs,
                  isBest: true,
                ),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Text('Last quiz: $recentDate', style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final ColorScheme cs;
  final bool isBest;

  const _StatTile({
    required this.label,
    required this.value,
    required this.cs,
    this.isBest = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isBest ? Colors.green.shade600 : cs.primary,
          )),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(
            fontSize: 13,
            color: cs.onSurfaceVariant,
          )),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final int index;
  final Map<String, dynamic> data;
  final ColorScheme cs;
  final ThemeData theme;

  const _HistoryItem({
    required this.index,
    required this.data,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final score = data['score'] as int? ?? 0;
    final total = data['total'] as int? ?? 0;
    final pct = data['percentage'] as int? ?? 0;
    final passed = pct >= 60;
    final createdAt = data['createdAt'] as String? ?? '';
    final date = createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: passed ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: passed ? Colors.green : Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('$score / $total', style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      )),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 60,
                          child: LinearProgressIndicator(
                            value: pct / 100,
                            minHeight: 6,
                            backgroundColor: cs.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation(
                              passed ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(date, style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  )),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: passed ? Colors.green.withValues(alpha: 0.08) : Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$pct%', style: TextStyle(
                fontWeight: FontWeight.bold,
                color: passed ? Colors.green.shade700 : Colors.red.shade400,
              )),
            ),
          ],
        ),
      ),
    );
  }
}
