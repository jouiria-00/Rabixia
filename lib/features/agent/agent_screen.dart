import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/demo_state.dart';
import '../../data/math_examples.dart';
import '../../shared/widgets.dart';

class AgentScreen extends StatefulWidget {
  const AgentScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;
  @override
  State<AgentScreen> createState() => _AgentScreenState();
}

class _AgentScreenState extends State<AgentScreen> {
  Timer? timer;
  late final TextEditingController input;
  String get route => widget.route;
  DemoState get state => widget.state;

  @override
  void initState() {
    super.initState();
    input = TextEditingController(
      text: route == '/agent/draft' ? state.agentQuestion : '',
    );
    if (route == '/agent/thinking' && !widget.preview) {
      timer = Timer(const Duration(milliseconds: 850), () {
        if (mounted) {
          replace(
            context,
            solveExample(state.agentQuestion) == null
                ? '/agent/error'
                : '/agent',
          );
        }
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void send(String value) {
    if (value.trim().isEmpty) {
      message(context, 'Enter a math question first.');
      return;
    }
    state.update(() => state.agentQuestion = value.trim());
    if (route == '/agent/empty') {
      open(context, '/agent/thinking');
    } else {
      replace(context, '/agent/thinking');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (route == '/agent/error') {
      return AppPage(
        title: 'Math Agent',
        action: AppActions(
          'Try example',
          () => send('2x + 6 = 14'),
          secondary: 'Edit question',
          onSecondary: () => replace(context, '/agent/draft'),
        ),
        children: [
          const Intro(
            'This question is outside the demo',
            'Try a simple linear equation such as 2x + 6 = 14 or the integral of x².',
            icon: Art('rabbit', height: 30),
          ),
          AppRow('Your question', detail: state.agentQuestion),
        ],
      );
    }
    if (route == '/agent/saved') {
      return AppPage(
        title: 'Saved solutions',
        action: AppButton(
          'Ask a question',
          () => replace(context, '/agent/empty'),
        ),
        children: [
          const Intro(
            'Pick up where you left off',
            'Open a past solution to review its steps.',
            icon: Art('bookmark', height: 25),
          ),
          if (state.savedSolutions.isEmpty)
            const AppRow(
              'No saved solutions yet',
              detail: 'Tap the bookmark on an answer to save it.',
            ),
          for (final item in state.savedSolutions)
            AppRow(
              item,
              detail: 'Worked solution',
              onTap: () {
                if (item.contains('∫')) {
                  state.update(() => state.expression = item);
                  open(context, '/scan/solution');
                } else {
                  state.update(() => state.agentQuestion = item);
                  open(context, '/agent');
                }
              },
            ),
        ],
      );
    }
    final busy = route == '/agent/thinking';
    final shown = !busy && route != '/agent/empty' && route != '/agent/draft';
    final answer = solveExample(state.agentQuestion);
    return AppPage(
      title: 'Math Agent',
      tab: route == '/agent/empty' ? 2 : null,
      trailing: IconButton(
        tooltip: 'Saved solutions',
        onPressed: () => open(context, '/agent/saved'),
        icon: const Art('bookmark', height: 23),
      ),
      action: busy
          ? AppButton('Cancel', () => replace(context, '/agent/draft'))
          : Row(
              children: [
                IconButton(
                  tooltip: 'Scan an equation',
                  onPressed: () => open(context, '/scan'),
                  icon: const Icon(Icons.photo_camera_outlined),
                ),
                Expanded(
                  child: TextField(
                    controller: input,
                    onSubmitted: send,
                    decoration: const InputDecoration(
                      hintText: 'Ask a math question…',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  tooltip: 'Send',
                  onPressed: () => send(input.text),
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
            ),
      children: [
        if (shown || busy) ...[
          AppRow('Can you help me solve this?', detail: state.agentQuestion),
          if (busy)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (shown && answer != null)
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Brand(),
                  const SizedBox(height: 13),
                  for (final step
                      in (route == '/agent/step'
                          ? answer.steps.take(1)
                          : answer.steps))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(step),
                    ),
                  if (route != '/agent/step') Equation(answer.result),
                ],
              ),
            ),
          if (route == '/agent/why' && answer != null)
            AppRow(
              answer.steps.first,
              detail: answer.result.endsWith('+ C')
                  ? 'The power rule reverses differentiation for a power of x.'
                  : 'The same operation on both sides keeps the equation balanced.',
            ),
          if (route == '/agent/saved-result') const AppRow('Solution saved'),
          if (route == '/agent/copied') const AppRow('Copied to clipboard'),
          if (shown && answer != null)
            Wrap(
              spacing: 8,
              children: [
                IconButton(
                  tooltip: 'Copy answer',
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: answer.result));
                    replace(context, '/agent/copied');
                  },
                ),
                IconButton(
                  tooltip: 'Save answer',
                  icon: const Icon(Icons.bookmark_border),
                  onPressed: () {
                    state.keepSolution(state.agentQuestion);
                    replace(context, '/agent/saved-result');
                  },
                ),
                TextButton(
                  onPressed: () => replace(context, '/agent/why'),
                  child: const Text('Why this step?'),
                ),
                TextButton(
                  onPressed: () => replace(context, '/agent/step'),
                  child: const Text('First step'),
                ),
              ],
            ),
        ] else ...[
          const SizedBox(height: 35),
          const Brand(large: true),
          const SizedBox(height: 18),
          const Intro(
            'Understand every step',
            'Try an example or ask your own question.',
            center: true,
          ),
          AppRow('Solve 2x + 6 = 14', onTap: () => send('2x + 6 = 14')),
          AppRow(
            'Integrate x²',
            detail: 'Power rule',
            onTap: () => send('∫ x² dx'),
          ),
        ],
        if (!busy)
          AppRow(
            'Equation graphs',
            detail: 'Explore a 2D plot or 3D surface',
            icon: const Art('chart', height: 24),
            onTap: () => open(context, '/graph/input'),
          ),
      ],
    );
  }
}
