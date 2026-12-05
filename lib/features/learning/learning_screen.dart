import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;
  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  Timer? timer;
  String get route => widget.route;
  DemoState get state => widget.state;
  String get lessonTitle => state.data.lessons[state.lessonIndex].title;
  int get lessonNumber => state.lessonIndex + 1;

  @override
  void initState() {
    super.initState();
    if (route.startsWith('/lesson/player/') &&
        route.endsWith('/play') &&
        !widget.preview) {
      timer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;
        final step = int.parse(route.split('/')[3]);
        replace(
          context,
          step < 3
              ? '/lesson/player/${step + 1}/play'
              : '/lesson/player/3/pause',
        );
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void practice() {
    state.begin('Practice');
    open(context, '/practice');
  }

  void openLesson(int index) {
    if (index > state.currentLessonIndex) {
      open(context, '/lesson/locked');
      return;
    }
    state.update(() => state.lessonIndex = index);
    open(context, '/lesson');
  }

  @override
  Widget build(BuildContext context) {
    if (route == '/path' || route == '/path/previous') return path();
    if (route == '/chapter') return chapter();
    if (route.startsWith('/lesson/player/')) return player();
    if (route == '/lesson/notes' || route == '/lesson/article') return notes();
    if (route == '/lesson/saved-empty' ||
        route == '/lesson/saved' && state.savedLessons.isEmpty) {
      return StatusPage(
        title: 'Saved Lessons',
        heading: 'No saved lessons yet',
        description: 'Save a lesson from its notes to find it here.',
        icon: const Art('bookmark', height: 34),
        action: AppButton('Explore lessons', () => startAt(context, '/path')),
      );
    }
    if (route == '/lesson/saved') {
      return AppPage(
        title: 'Saved Lessons',
        action: AppButton('Explore lessons', () => startAt(context, '/path')),
        children: [
          for (final index in state.savedLessons) ...[
            AppRow(
              state.data.lessons[index].title,
              detail: 'Algebra Basics · Lesson ${index + 1}',
              icon: const Art('path', height: 25),
              onTap: () => openLesson(index),
            ),
            TextButton(
              onPressed: () =>
                  state.update(() => state.savedLessons.remove(index)),
              child: const Text('Remove saved lesson'),
            ),
          ],
        ],
      );
    }
    if (route == '/lesson/locked') {
      return StatusPage(
        title: 'Lesson Locked',
        heading: 'Keep going!',
        description:
            'Finish the current lesson to unlock the next part of the path.',
        icon: const Icon(Icons.lock_outline, color: orange, size: 40),
        action: AppButton('Continue learning', () {
          state.update(() => state.lessonIndex = state.currentLessonIndex);
          replace(context, '/lesson');
        }),
      );
    }
    if (route == '/lesson/topic-summary') {
      return AppPage(
        title: 'Topic summary',
        action: AppActions(
          'Continue learning',
          () => startAt(context, '/path'),
          secondary: 'Review lesson notes',
          onSecondary: () => open(context, '/lesson/notes'),
        ),
        children: const [
          Intro(
            'Algebra Basics',
            'You practiced inverse operations and checked your answers.',
            icon: Icon(Icons.check_circle_outline),
          ),
          AppRow('Key idea', detail: 'Keep both sides balanced'),
          AppRow('Next topic', detail: 'Linear Equations'),
        ],
      );
    }
    if (route == '/lesson/resources') {
      return AppPage(
        title: 'Lesson resources',
        action: AppButton('Start practice', practice),
        children: [
          Intro(
            lessonTitle,
            'Use these materials before practice or return to them later.',
            icon: const Art('path', height: 24),
          ),
          AppRow(
            'Concept article',
            detail: 'How to isolate the variable',
            onTap: () => open(context, '/lesson/article'),
          ),
          AppRow(
            'Worked examples',
            detail: 'Examples with steps',
            onTap: () => open(context, '/lesson/player/1/pause'),
          ),
          AppRow(
            'Lesson notes',
            detail: 'Review and save the key steps',
            onTap: () => open(context, '/lesson/notes'),
          ),
        ],
      );
    }
    return lesson();
  }

  Widget path() {
    return AppPage(
      title: 'Learning Path',
      tab: route == '/path' ? 1 : null,
      trailing: IconButton(
        tooltip: 'Chapters',
        icon: const Icon(Icons.menu_book),
        onPressed: () => open(context, '/chapter'),
      ),
      action: AppRow(
        'Chapter 1',
        detail: 'Algebra Basics · ${state.lessonComplete ? '4' : '3'} / 8',
        onTap: () => open(context, '/chapter'),
      ),
      children: [
        SizedBox(
          height: 495,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: PathPainter())),
              const Positioned(
                top: 8,
                right: 0,
                child: Art('castle', height: 119, width: 110),
              ),
              const Positioned(
                top: 219,
                left: 0,
                child: Art('mascot', height: 108, width: 100),
              ),
              for (var i = 0; i < 4; i++)
                Align(
                  alignment: [
                    const Alignment(-.08, -.84),
                    const Alignment(-.43, -.29),
                    const Alignment(.47, .17),
                    const Alignment(-.07, .69),
                  ][i],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        label: lessonStatus(i + 1),
                        child: SizedBox.square(
                          dimension: 66,
                          child: AppButton(
                            i + 1 < state.currentLessonIndex
                                ? '✓'
                                : i + 1 == state.currentLessonIndex
                                ? '▶'
                                : '•',
                            () => openLesson(i + 1),
                            icon: i + 1 > state.currentLessonIndex
                                ? Icons.lock_outline
                                : null,
                          ),
                        ),
                      ),
                      if (i + 1 < state.currentLessonIndex)
                        const Text('★★★', style: TextStyle(color: gold)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String lessonStatus(int index) {
    if (index < state.currentLessonIndex) return 'Complete';
    if (index == state.currentLessonIndex) return 'Current lesson';
    return 'Locked';
  }

  Widget chapter() => AppPage(
    title: 'Chapter 1',
    children: [
      const Intro('Algebra Basics', 'Follow the lessons in order.'),
      Text(state.lessonComplete ? '4 / 8 lessons' : '3 / 8 lessons'),
      const SizedBox(height: 9),
      progress(state.lessonComplete ? .5 : .375),
      const SizedBox(height: 24),
      ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: state.data.lessons.length,
        itemBuilder: (context, i) {
          final lesson = state.data.lessons[i];
          final locked = i > state.currentLessonIndex;
          return AppRow(
            lesson.title,
            detail: lessonStatus(i),
            icon: Icon(
              locked
                  ? Icons.lock_outline
                  : i < state.currentLessonIndex
                  ? Icons.check_circle_outline
                  : Icons.play_circle_outline,
              color: orange,
            ),
            selected: i == state.currentLessonIndex,
            onTap: () => openLesson(i),
          );
        },
      ),
    ],
  );

  Widget board(String equation, {VoidCallback? onTap}) => Panel(
    tint: true,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 19),
      child: Column(
        children: [
          Equation(equation),
          if (onTap != null)
            const Icon(Icons.play_circle_fill, size: 46, color: orange),
        ],
      ),
    ),
  );

  Widget lesson() => AppPage(
    title: 'Lesson $lessonNumber of 8',
    action: AppButton(
      route == '/lesson/video' ? 'Start Lesson' : 'Start Practice',
      route == '/lesson/video'
          ? () => open(context, '/lesson/player/1/play')
          : practice,
      icon: Icons.arrow_forward,
    ),
    children: [
      progress(lessonNumber / 8, count: 8),
      const SizedBox(height: 19),
      Intro(
        lessonTitle,
        state.lessonIndex >= 2
            ? 'Learn how to solve linear equations step by step.'
            : 'Work through an algebra example step by step.',
      ),
      board(
        state.data.lessonExamples[state.lessonIndex].equations.first,
        onTap: () => open(context, '/lesson/player/1/play'),
      ),
      if (route == '/lesson/video')
        Wrap(
          spacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: () => message(context, 'You are viewing the overview'),
              child: const Text('Overview'),
            ),
            OutlinedButton(
              onPressed: () => open(context, '/lesson/notes'),
              child: const Text('Notes'),
            ),
            OutlinedButton(
              onPressed: () => open(context, '/lesson/resources'),
              child: const Text('Resources'),
            ),
          ],
        )
      else ...[
        AppRow(
          'Lesson Notes',
          icon: const Art('path', height: 23),
          onTap: () => open(context, '/lesson/notes'),
        ),
        AppRow(
          'Practice',
          detail: '2 questions',
          icon: const Art('target', height: 23),
          onTap: practice,
        ),
        AppRow(
          'Quiz',
          detail: 'Test your understanding',
          icon: const Art('trophy', height: 23),
          onTap: () {
            state.begin('Quiz');
            open(context, '/quiz');
          },
        ),
        AppRow('Watch the lesson', onTap: () => open(context, '/lesson/video')),
      ],
    ],
  );

  Widget player() {
    final step = int.parse(route.split('/')[3]);
    final playing = route.endsWith('/play');
    final example = state.data.lessonExamples[state.lessonIndex];
    final data = example.steps[step - 1];
    void go(int n, bool play) {
      timer?.cancel();
      replace(context, '/lesson/player/$n/${play ? 'play' : 'pause'}');
    }

    return AppPage(
      title: lessonTitle,
      action: AppActions(
        step == 3 ? 'Start practice' : 'Next step',
        step == 3 ? practice : () => go(step + 1, playing),
        secondary: 'Lesson notes',
        onSecondary: () => open(context, '/lesson/notes'),
      ),
      children: [
        Text('Step $step of 3'),
        const SizedBox(height: 9),
        progress(step / 3, count: 3),
        const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: board(example.equations[step - 1]),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous step',
              onPressed: step > 1 ? () => go(step - 1, playing) : null,
              icon: const Icon(Icons.skip_previous),
            ),
            IconButton.filled(
              tooltip: playing ? 'Pause' : 'Play',
              onPressed: () => go(step, !playing),
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            ),
            IconButton(
              tooltip: 'Next step',
              onPressed: step < 3 ? () => go(step + 1, playing) : null,
              icon: const Icon(Icons.skip_next),
            ),
            IconButton(
              tooltip: 'Replay',
              onPressed: () => go(1, true),
              icon: const Icon(Icons.replay),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Intro(data.title, data.detail),
      ],
    );
  }

  Widget notes() {
    final article = route == '/lesson/article';
    final example = state.data.lessonExamples[state.lessonIndex];
    final saved = state.savedLessons.contains(state.lessonIndex);
    return AppPage(
      title: article ? 'Concept article' : 'Lesson Notes',
      action: AppActions(
        'Start Practice',
        practice,
        secondary: saved ? 'Saved · Remove' : 'Save lesson',
        onSecondary: () {
          state.update(() {
            if (saved) {
              state.savedLessons.remove(state.lessonIndex);
            } else {
              state.savedLessons.add(state.lessonIndex);
            }
          });
          message(context, saved ? 'Lesson removed' : 'Lesson saved');
        },
      ),
      children: [
        if (article)
          const Intro(
            'Isolate the variable',
            'Do the same operation on each side to keep the equation balanced.',
          ),
        Equation(example.equations.first),
        for (final step in example.steps)
          AppRow(step.title, detail: step.detail),
        Equation(example.check),
      ],
    );
  }
}

class PathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .47, 38)
      ..cubicTo(
        size.width * .8,
        137,
        size.width * .09,
        97,
        size.width * .3,
        172,
      )
      ..cubicTo(
        size.width * .45,
        236,
        size.width * .88,
        212,
        size.width * .7,
        285,
      )
      ..cubicTo(
        size.width * .49,
        329,
        size.width * .12,
        336,
        size.width * .46,
        414,
      );
    final paint = Paint()
      ..color = brightOrange
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (final segment in path.computeMetrics()) {
      for (double n = 0; n < segment.length; n += 12) {
        canvas.drawPath(segment.extractPath(n, n + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(PathPainter oldDelegate) => false;
}
