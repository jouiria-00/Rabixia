import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.route, required this.state});
  final String route;
  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (route == '/progress/overview') {
      return AppPage(
        title: 'My Progress',
        action: AppActions(
          'Continue learning',
          () {
            state.update(() => state.lessonIndex = state.currentLessonIndex);
            open(context, '/lesson');
          },
          secondary: 'See achievements',
          onSecondary: () => open(context, '/achievements'),
        ),
        children: [
          const Intro(
            'Your learning journey',
            'Track completed lessons and rewards.',
            icon: Art('chart', height: 25),
          ),
          AppRow(
            'Algebra Basics',
            detail: state.lessonComplete
                ? '4 of 8 lessons complete'
                : '3 of 8 lessons complete',
            onTap: () => open(context, '/chapter'),
          ),
          AppRow(
            'Current streak',
            detail: '12 days',
            onTap: () => open(context, '/progress/streak'),
          ),
          AppRow(
            'Experience',
            detail: '${state.xp} of 1,500 XP',
            onTap: () => open(context, '/leaderboard'),
          ),
        ],
      );
    }
    if (route == '/progress/streak' || route == '/progress/stars') {
      final streak = route.endsWith('/streak');
      return AppPage(
        title: streak ? 'Day Streak' : 'Your Stars',
        center: true,
        action: AppButton('Practice today', () {
          state.begin('Practice');
          open(context, '/practice');
        }),
        children: [
          Art(streak ? 'flame' : 'star', height: 112),
          const SizedBox(height: 20),
          Intro(
            streak ? '12 day streak' : '${state.stars} stars',
            streak
                ? 'Keep going! A little practice goes a long way.'
                : 'Earn stars by practicing and completing lessons.',
            center: true,
          ),
          if (streak)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (day) => Chip(
                      label: Text(day),
                      padding: EdgeInsets.zero,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )
                  .toList(),
            ),
        ],
      );
    }
    if (route.startsWith('/badge/') || route == '/progress/badge-unlock') {
      final unlock = route == '/progress/badge-unlock';
      final title =
          {
            '/badge/early': 'Early Learner',
            '/badge/streak': 'Streak Master',
            '/badge/quiz': 'Quiz Pro',
          }[route] ??
          'Problem Solver';
      return StatusPage(
        title: 'Achievements',
        heading: unlock ? 'Badge unlocked!' : title,
        description: unlock
            ? 'You earned the Problem Solver badge.'
            : 'Practice and finish lessons to earn badges.',
        icon: const Art('trophy', height: 66),
        action: AppActions(
          unlock ? 'See achievements' : 'Start practice',
          () {
            if (unlock) {
              replace(context, '/achievements');
            } else {
              state.begin('Practice');
              open(context, '/practice');
            }
          },
          secondary: 'Continue learning',
          onSecondary: () => startAt(context, '/path'),
        ),
      );
    }
    return AppPage(
      title: 'Achievements',
      children: [
        const Art('trophy', height: 115),
        const SizedBox(height: 15),
        const Intro(
          'Problem Solver',
          'Solve 50 practice questions.',
          center: true,
        ),
        progress(.64),
        const SizedBox(height: 5),
        const Text(
          '32 / 50',
          textAlign: TextAlign.end,
          style: TextStyle(color: orange),
        ),
        const SizedBox(height: 22),
        Text('All Achievements', style: text.titleLarge),
        const SizedBox(height: 10),
        AppRow(
          'Early Learner',
          detail: 'Complete your first lesson.',
          icon: const Icon(Icons.bolt, color: orange),
          onTap: () => open(context, '/badge/early'),
        ),
        AppRow(
          'Streak Master',
          detail: 'Keep a 7-day streak.',
          icon: const Art('flame', height: 25),
          onTap: () => open(context, '/badge/streak'),
        ),
        AppRow(
          'Quiz Pro',
          detail: 'Score 100% on a quiz.',
          icon: const Art('trophy', height: 25),
          onTap: () => open(context, '/badge/quiz'),
        ),
      ],
    );
  }
}
