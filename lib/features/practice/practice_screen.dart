import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.route, required this.state});
  final String route;
  final DemoState state;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  String get route => widget.route;
  DemoState get state => widget.state;
  int selected = -1;
  int get number => route.startsWith('/quiz/2/') ? 2 : 1;
  bool get wrong => route.contains('/wrong-');
  bool get correct => route.endsWith('/correct');

  @override
  void initState() {
    super.initState();
    final last = route.split('/').last.replaceFirst('wrong-', '');
    if (last.length == 1 && 'abcd'.contains(last)) {
      selected = 'abcd'.indexOf(last);
    }
    if (route == '/practice') selected = 1;
  }

  @override
  Widget build(BuildContext context) {
    if (route.startsWith('/leaderboard')) return leaderboard();
    if (route.startsWith('/challenge/')) return challenge();
    if (correct || route == '/practice/reward') return correctAnswer();
    if (route == '/practice/complete') return summary();
    if (route == '/practice/no-lives') {
      return StatusPage(
        title: state.mode,
        heading: 'You’re out of lives',
        description: 'Review the worked example, then try a fresh session.',
        icon: const Icon(Icons.favorite_border, color: orange, size: 39),
        action: AppActions(
          'Review lesson',
          () => open(context, '/lesson/notes'),
          secondary: 'Restart practice',
          onSecondary: () {
            state.begin('Practice');
            replace(context, '/practice');
          },
        ),
      );
    }
    if (route == '/quiz/review') {
      return AppPage(
        title: 'Quiz review',
        action: AppActions(
          'Practice again',
          () {
            state.begin('Practice');
            replace(context, '/practice');
          },
          secondary: 'Done',
          onSecondary: () => startAt(context, '/home'),
        ),
        children: [
          const Intro(
            'Review your answers',
            'Look back at the worked examples.',
            icon: Art('trophy', height: 26),
          ),
          for (final question in state.data.questions)
            AppRow(
              question.equation,
              detail: question.hint,
              onTap: () => open(context, '/lesson/notes'),
            ),
        ],
      );
    }
    return question();
  }

  Widget question() {
    final q = state.data.questions[number - 1];
    final colors = Theme.of(context).colorScheme;
    final title =
        route.startsWith('/quiz') && state.mode == 'Practice' && number == 1
        ? 'Quiz'
        : state.mode;
    return AppPage(
      title: title,
      trailing: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Row(
          children: List.generate(
            3,
            (i) => Icon(
              i < state.lives ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: colors.error,
            ),
          ),
        ),
      ),
      action: AppButton(
        wrong ? 'Try again' : 'Check Answer',
        selected < 0
            ? null
            : () {
                if (wrong) {
                  if (state.lives == 0) {
                    replace(context, '/practice/no-lives');
                    return;
                  }
                  replace(
                    context,
                    number == 2
                        ? '/quiz/2/b'
                        : route.startsWith('/quiz')
                        ? '/quiz'
                        : '/practice',
                  );
                  return;
                }
                if (selected == q.correct) {
                  state.reward();
                  replace(
                    context,
                    number == 2 ? '/quiz/2/correct' : '/practice/correct',
                  );
                } else {
                  state.update(() {
                    if (state.lives > 0) state.lives--;
                  });
                  final choice = 'abcd'[selected];
                  replace(
                    context,
                    number == 2
                        ? '/quiz/2/wrong-$choice'
                        : route.startsWith('/quiz')
                        ? '/quiz/1/wrong-$choice'
                        : '/practice/wrong-$choice',
                  );
                }
              },
        icon: Icons.arrow_forward,
      ),
      children: [
        progress(number / 2, count: 6),
        const SizedBox(height: 23),
        Text('Solve for x:', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Equation(q.equation),
        const SizedBox(height: 10),
        for (var i = 0; i < q.choices.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            child: AppRow(
              q.choices[i],
              icon: Chip(label: Text('ABCD'[i])),
              selected: selected == i,
              onTap: wrong ? null : () => setState(() => selected = i),
            ),
          ),
        if (wrong)
          Panel(
            tint: true,
            child: Text(
              'Not quite. ${q.hint}',
              style: TextStyle(color: colors.error),
            ),
          ),
      ],
    );
  }

  Widget correctAnswer() {
    final q = state.data.questions[number - 1];
    return AppPage(
      title: 'Answer',
      center: true,
      action: AppButton(number == 2 ? 'See results' : 'Next Question', () {
        if (number == 2) {
          state.update(() {
            state.lessonComplete = true;
            if (state.mode == 'Daily Challenge') state.challengeComplete = true;
          });
          replace(
            context,
            state.mode == 'Daily Challenge'
                ? '/challenge/complete'
                : '/practice/complete',
          );
        } else {
          replace(context, '/quiz/2/b');
        }
      }, icon: Icons.arrow_forward),
      children: [
        const Art('celebration', height: 168),
        const SizedBox(height: 13),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.star, size: 37, color: gold),
            Icon(Icons.star, size: 37, color: gold),
            Icon(Icons.star_border, size: 37, color: gold),
          ],
        ),
        const Intro('Correct!', '', center: true),
        Equation('${q.equation}  ⇒  ${q.choices[q.correct]}'),
        const Text(
          '+20 XP',
          textAlign: TextAlign.center,
          style: TextStyle(color: orange, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget summary() => AppPage(
    title: 'Practice Complete',
    center: true,
    action: AppActions(
      state.mode == 'Quiz' ? 'Review answers' : 'Continue learning',
      () => replace(
        context,
        state.mode == 'Quiz' ? '/quiz/review' : '/lesson/topic-summary',
      ),
      secondary: 'Practice again',
      onSecondary: () {
        state.begin('Practice');
        replace(context, '/practice');
      },
    ),
    children: [
      const Art('trophy', height: 115),
      const SizedBox(height: 20),
      const Intro(
        'Great work!',
        'Two questions complete · +40 XP · 4 stars',
        center: true,
      ),
      AppRow(
        'View achievements',
        onTap: () => open(context, '/progress/badge-unlock'),
      ),
    ],
  );

  Widget challenge() {
    final done = route == '/challenge/complete' || state.challengeComplete;
    return AppPage(
      title: 'Daily Challenge',
      center: done,
      action: AppActions(
        done ? 'Back to Home' : 'Start challenge',
        () {
          if (done) {
            startAt(context, '/home');
            return;
          }
          state.begin('Daily Challenge');
          open(context, '/practice');
        },
        secondary: 'See leaderboard',
        onSecondary: () => open(context, '/leaderboard'),
      ),
      children: [
        Intro(
          done ? 'Challenge complete!' : 'One equation. One challenge.',
          done
              ? 'Come back tomorrow for a new problem.'
              : 'Try today’s problem at your own pace and add to your practice streak.',
          center: done,
          icon: Art(done ? 'trophy' : 'target', height: 34),
        ),
        if (!done) const AppRow('Today’s topic', detail: 'Linear Equations'),
      ],
    );
  }

  Widget leaderboard() {
    final all = route.endsWith('/all-time');
    final ranks = state.data.ranks;
    return AppPage(
      title: 'Leaderboard',
      children: [
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('This Week'),
                selected: !all,
                onSelected: (_) {
                  if (all) replace(context, '/leaderboard');
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('All Time'),
                selected: all,
                onSelected: (_) {
                  if (!all) replace(context, '/leaderboard/all-time');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [podium(1, all), podium(0, all), podium(2, all)],
        ),
        const SizedBox(height: 20),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ranks.length - 3,
          itemBuilder: (context, i) {
            final rank = ranks[i + 3];
            return AppRow(
              rank.name,
              detail: '${rank.xp * (all ? 8 : 1)} XP',
              icon: CircleAvatar(child: Text('${i + 4}')),
            );
          },
        ),
      ],
    );
  }

  Widget podium(int index, bool all) {
    final rank = state.data.ranks[index];
    return Expanded(
      child: Panel(
        tint: true,
        child: Column(
          children: [
            Icon(
              Icons.emoji_events,
              color: index == 0 ? gold : orange,
              size: index == 0 ? 46 : 30,
            ),
            const SizedBox(height: 6),
            Text(rank.name, textAlign: TextAlign.center),
            Text('${rank.xp * (all ? 8 : 1)} XP', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
