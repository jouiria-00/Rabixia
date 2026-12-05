import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/demo_state.dart';
import '../../data/math_examples.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final form = GlobalKey<FormState>();
  late String text = widget.state.expression;
  bool flash = false;
  Timer? timer;
  String get route => widget.route;
  DemoState get state => widget.state;

  @override
  void initState() {
    super.initState();
    if (widget.preview) return;
    if (route == '/scan/loading') {
      timer = Timer(const Duration(milliseconds: 780), () {
        if (mounted) {
          replace(
            context,
            solveExample(state.expression) == null
                ? '/scan/unreadable'
                : '/scan/review',
          );
        }
      });
    }
    if (route == '/scan/analyzing') {
      timer = Timer(const Duration(milliseconds: 780), () {
        if (mounted) {
          replace(
            context,
            solveExample(state.expression) == null
                ? '/scan/unreadable'
                : '/scan/solution',
          );
        }
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (route == '/scan/camera' ||
        route == '/scan/loading' ||
        route == '/scan/analyzing') {
      return camera();
    }
    if (route == '/scan/manual' || route == '/scan/review') return review();
    if (route == '/scan/solution' || route == '/scan/result') return solution();
    if (route == '/scan/unreadable') {
      return StatusPage(
        title: 'Scan & Solve',
        heading: 'We couldn’t read the equation',
        description:
            'Try the example image in better lighting or type the expression manually.',
        icon: const Icon(
          Icons.document_scanner_outlined,
          color: orange,
          size: 38,
        ),
        action: AppActions(
          'Retake photo',
          () => replace(context, '/scan/camera'),
          secondary: 'Type manually',
          onSecondary: () => replace(context, '/scan/manual'),
        ),
      );
    }
    if (route == '/scan/permission') {
      return StatusPage(
        title: 'Scan & Solve',
        heading: 'Allow camera access',
        description:
            'This classroom demo opens a camera preview with a built-in sample equation.',
        icon: const Icon(Icons.photo_camera_outlined, color: orange, size: 38),
        action: AppActions(
          'Open demo camera',
          () => replace(context, '/scan/camera'),
          secondary: 'Choose an image',
          onSecondary: () => replace(context, '/scan/gallery'),
        ),
      );
    }
    if (route == '/scan/gallery') {
      return AppPage(
        title: 'Choose Image',
        action: AppActions(
          'Use Image',
          () {
            state.update(() => state.expression = '∫ x² dx');
            replace(context, '/scan/loading');
          },
          secondary: 'Use blurry sample',
          onSecondary: () {
            state.update(() => state.expression = '??');
            replace(context, '/scan/loading');
          },
        ),
        children: const [
          Intro('Recent images', 'Choose from the built-in demo images.'),
          Equation('∫ x² dx'),
          AppRow('equation-photo.jpg', detail: 'Sample equation'),
        ],
      );
    }
    return AppPage(
      header: const Brand(),
      action: Column(
        children: [
          AppButton(
            'Scan Equation',
            () => open(context, '/scan/permission'),
            icon: Icons.photo_camera_outlined,
          ),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => open(context, '/scan/gallery'),
                  child: const Text('Choose Image'),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => open(context, '/scan/manual'),
                  child: const Text('Type Manually'),
                ),
              ),
            ],
          ),
        ],
      ),
      children: const [
        SizedBox(height: 27),
        Intro(
          'Scan & Solve',
          'Take a photo of a math problem and see a step-by-step solution.',
        ),
        Equation('∫ x² dx'),
        Art('mascot', height: 178),
      ],
    );
  }

  Widget camera() {
    final busy = route != '/scan/camera';
    return AppPage(
      title: 'Scan & Solve',
      trailing: IconButton(
        tooltip: 'Flash',
        icon: Icon(flash ? Icons.flash_on : Icons.flash_off),
        onPressed: () => setState(() => flash = !flash),
      ),
      action: AppActions(
        busy ? 'Cancel' : 'Capture sample',
        () {
          if (busy) {
            timer?.cancel();
            replace(context, '/scan');
          } else {
            state.update(() => state.expression = '∫ x² dx');
            replace(context, '/scan/loading');
          }
        },
        secondary: busy ? null : 'Choose Image',
        onSecondary: () => replace(context, '/scan/gallery'),
      ),
      children: [
        Container(
          decoration: BoxDecoration(
            color: flash ? peach : night,
            borderRadius: BorderRadius.circular(22),
          ),
          constraints: const BoxConstraints(minHeight: 360),
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.center_focus_strong_outlined,
                size: 72,
                color: flash ? orange : brightOrange,
              ),
              Equation(state.expression),
              if (busy)
                Text(
                  route == '/scan/loading'
                      ? 'Reading your equation…'
                      : 'Finding a step-by-step solution…',
                  style: TextStyle(color: flash ? ink : white),
                  textAlign: TextAlign.center,
                ),
              if (busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ],
    );
  }

  Widget review() {
    final manual = route == '/scan/manual';
    return AppPage(
      title: manual ? 'Type Equation' : 'Review scan',
      action: AppActions(
        'Solve equation',
        () {
          if (!(form.currentState?.validate() ?? false)) return;
          state.update(() => state.expression = text.trim());
          replace(context, '/scan/analyzing');
        },
        secondary: 'Retake photo',
        onSecondary: () => replace(context, '/scan/camera'),
      ),
      children: [
        Intro(
          manual
              ? 'What would you like to solve?'
              : 'Is this the right expression?',
          manual
              ? 'Try 2x + 6 = 14 or ∫ x² dx.'
              : 'Check the recognized math before solving. Tap the field to correct mistakes.',
          icon: Icon(
            manual ? Icons.edit_outlined : Icons.document_scanner_outlined,
          ),
        ),
        Form(
          key: form,
          child: AppField(
            manual ? 'Equation' : 'Recognized expression',
            initialValue: text,
            validator: requiredField,
            onChanged: (value) => text = value,
          ),
        ),
      ],
    );
  }

  Widget solution() {
    final result = route == '/scan/result';
    final answer = solveExample(state.expression) ?? solveExample('∫ x² dx')!;
    return AppPage(
      title: 'Solution',
      action: AppActions(
        result ? 'Show Steps' : 'Save solution',
        () {
          if (result) {
            replace(context, '/scan/solution');
          } else {
            state.keepSolution(answer.expression);
            message(context, 'Solution saved');
          }
        },
        secondary: 'Explore an equation graph',
        onSecondary: () => open(context, '/graph/input'),
      ),
      children: [
        Equation(answer.expression),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Steps'),
                selected: !result,
                onSelected: (_) {
                  if (result) replace(context, '/scan/solution');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: const Text('Result'),
                selected: result,
                onSelected: (_) {
                  if (!result) replace(context, '/scan/result');
                },
              ),
            ),
          ],
        ),
        if (!result) ...[
          const SizedBox(height: 18),
          for (var i = 0; i < answer.steps.length; i++)
            AppRow(
              answer.steps[i],
              icon: CircleAvatar(child: Text('${i + 1}')),
            ),
        ],
        const SizedBox(height: 17),
        const Text('Final Answer'),
        Equation(answer.result),
        TextButton.icon(
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Copy result'),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: answer.result));
            message(context, 'Copied');
          },
        ),
      ],
    );
  }
}
