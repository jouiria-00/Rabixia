import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.route, required this.state});
  final String route;
  final DemoState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (route == '/notifications/empty' ||
        route == '/notifications' && state.readNotifications) {
      return StatusPage(
        title: 'Notifications',
        heading: 'You’re all caught up',
        description: 'Lesson and streak reminders will appear here.',
        icon: const Art('bell', height: 32),
        action: AppButton('Back to Home', () => startAt(context, '/home')),
      );
    }
    if (route == '/notifications') {
      return AppPage(
        title: 'Notifications',
        trailing: TextButton(
          onPressed: () => state.update(() => state.readNotifications = true),
          child: const Text('Mark all read'),
        ),
        children: [
          AppRow(
            'Keep your streak going!',
            detail: 'A short lesson is enough to stay on track.',
            icon: const Art('flame', height: 26),
            onTap: () => open(context, '/progress/streak'),
          ),
          AppRow(
            'Your next lesson is ready',
            detail: 'Continue Algebra Basics.',
            icon: const Art('path', height: 25),
            onTap: () => continueLesson(context),
          ),
        ],
      );
    }
    final firstName = state.name.trim().split(' ').first;
    return AppPage(
      header: const Brand(),
      tab: 0,
      trailing: IconButton(
        tooltip: 'Notifications',
        icon: const Art('bell', height: 24),
        onPressed: () => open(context, '/notifications'),
      ),
      children: [
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Intro('Hello, $firstName!', 'Keep your streak going!'),
            ),
            SizedBox(
              width: 79,
              child: Panel(
                tint: true,
                onTap: () => open(context, '/progress/streak'),
                child: const Column(
                  children: [Art('flame', height: 25), Text('12 Days')],
                ),
              ),
            ),
          ],
        ),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => continueLesson(context),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [brightOrange, orange],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Continue Learning',
                        style: TextStyle(color: white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Algebra Adventure',
                        style: text.titleLarge?.copyWith(color: white),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        state.lessonComplete
                            ? 'Lesson 4 of 8'
                            : 'Lesson 3 of 8',
                        style: const TextStyle(color: white),
                      ),
                    ],
                  ),
                ),
                const Art('castle', height: 94, width: 82),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            quick(context, 'Practice', 'practice', '/practice'),
            const SizedBox(width: 5),
            quick(context, 'Quiz', 'trophy', '/quiz'),
            const SizedBox(width: 5),
            quick(
              context,
              'Daily Challenge',
              'target',
              state.challengeComplete
                  ? '/challenge/complete'
                  : '/challenge/daily',
            ),
          ],
        ),
        Panel(
          onTap: () => open(context, '/progress/overview'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Progress', style: text.titleMedium),
              const SizedBox(height: 6),
              const Text('Chapter 1 · Algebra Basics'),
              const SizedBox(height: 12),
              progress(state.lessonComplete ? .5 : .375),
              const SizedBox(height: 5),
              Text(state.lessonComplete ? '4 / 8' : '3 / 8'),
            ],
          ),
        ),
        AppRow(
          'Leaderboard',
          icon: const Art('trophy', height: 24),
          onTap: () => open(context, '/leaderboard'),
        ),
      ],
    );
  }

  void continueLesson(BuildContext context) {
    state.update(() => state.lessonIndex = state.currentLessonIndex);
    open(context, '/lesson');
  }

  Widget quick(BuildContext context, String label, String art, String route) {
    return Expanded(
      child: Panel(
        tint: true,
        onTap: () {
          if (route == '/practice' || route == '/quiz') state.begin(label);
          open(context, route);
        },
        child: Column(
          children: [
            Art(art, height: 26),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
