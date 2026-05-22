import 'package:flutter/material.dart';
import 'quiz_screen.dart';
import 'images_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              cs.primary.withValues(alpha: 0.08),
              cs.surface,
              cs.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 48),
                Icon(Icons.quiz_rounded, size: 64, color: cs.primary),
                const SizedBox(height: 12),
                Text('QuizMaster', style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                )),
                const SizedBox(height: 4),
                Text('Test your knowledge', style: theme.textTheme.bodyLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                )),
                const SizedBox(height: 48),
                _MenuCard(
                  icon: Icons.play_circle_filled_rounded,
                  title: 'Take a Quiz',
                  subtitle: 'Answer trivia questions from various categories',
                  color: cs.primary,
                  onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const QuizScreen()),
                  ),
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  icon: Icons.image_rounded,
                  title: 'Browse Images',
                  subtitle: 'Search beautiful Unsplash photos',
                  color: cs.tertiary,
                  onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const ImagesScreen()),
                  ),
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  icon: Icons.history_rounded,
                  title: 'Quiz History',
                  subtitle: 'Review your past quiz results',
                  color: cs.secondary,
                  onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const HistoryScreen()),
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

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
                    const SizedBox(height: 2),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
