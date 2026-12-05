import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/demo_state.dart';
import '../../shared/theme.dart';
import '../../shared/widgets.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({
    super.key,
    required this.route,
    required this.state,
    required this.preview,
  });
  final String route;
  final DemoState state;
  final bool preview;

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  Timer? timer;
  int replay = 0;
  double angle = .6;
  final form = GlobalKey<FormState>();
  DemoState get state => widget.state;
  String get route => widget.route;

  @override
  void initState() {
    super.initState();
    if (route == '/graph/rendering' && !widget.preview) {
      timer = Timer(const Duration(milliseconds: 725), () {
        if (!mounted) return;
        final equation = state.graphInput
            .replaceAll(' ', '')
            .replaceAll('²', '^2')
            .toLowerCase();
        final supported = state.graph3d
            ? equation == 'z=x^2+y^2'
            : ['y=x^2', 'y=sin(x)'].contains(equation);
        replace(
          context,
          !supported
              ? '/graph/unsupported'
              : state.graph3d
              ? '/graph/result'
              : '/graph/result-2d',
        );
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
    if (route == '/graph/rendering') {
      return StatusPage(
        title: 'Equation graph',
        heading: 'Preparing your graph',
        description: 'Your equation stays available while the preview loads.',
        icon: const Art('chart', height: 32),
        busy: true,
        action: AppButton('Cancel rendering', () {
          timer?.cancel();
          Navigator.pop(context);
        }),
      );
    }
    if (route == '/graph/unsupported') {
      return StatusPage(
        title: 'Equation graph',
        heading: 'This expression can’t be plotted',
        description:
            'Try y = x², y = sin(x), or z = x² + y². Choose the matching graph type.',
        icon: const Art('chart', height: 32),
        action: AppActions(
          'Edit equation',
          () => Navigator.pop(context),
          secondary: 'Back to Math Agent',
          onSecondary: () => startAt(context, '/agent/empty'),
        ),
      );
    }
    if (route == '/graph/result' || route == '/graph/result-2d') {
      return result();
    }
    return AppPage(
      title: 'Equation graphs',
      action: AppButton('Generate graph', () {
        if (form.currentState?.validate() ?? false) {
          open(context, '/graph/rendering');
        }
      }),
      children: [
        const Intro(
          'See the shape of an equation',
          'Choose a 2D plot or a 3D surface, then enter a supported function.',
          icon: Art('chart', height: 28),
        ),
        Form(
          key: form,
          child: AppField(
            'Function',
            key: ValueKey(state.graph3d),
            initialValue: state.graphInput,
            validator: requiredField,
            onChanged: (value) => state.graphInput = value,
          ),
        ),
        Wrap(
          spacing: 10,
          children: [
            ChoiceChip(
              label: const Text('2D plot'),
              selected: !state.graph3d,
              onSelected: (_) => select(false),
            ),
            ChoiceChip(
              label: const Text('3D surface'),
              selected: state.graph3d,
              onSelected: (_) => select(true),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text('Domain: ±${state.graphDomain.round()} on each axis'),
        Slider(
          value: state.graphDomain,
          min: 1,
          max: 4,
          divisions: 3,
          onChanged: (value) => state.update(() => state.graphDomain = value),
        ),
      ],
    );
  }

  void select(bool is3d) {
    if (state.graph3d == is3d) return;
    state.update(() {
      state.graph3d = is3d;
      state.graphInput = is3d ? 'z = x² + y²' : 'y = x²';
    });
  }

  Widget result() {
    final surface = route == '/graph/result';
    final sine = !surface && state.graphInput.contains('sin');
    return AppPage(
      title: 'Equation graph',
      action: AppActions(
        'Replay animation',
        () => setState(() => replay++),
        secondary: 'Edit equation',
        onSecondary: () => Navigator.pop(context),
      ),
      children: [
        Intro(
          surface
              ? 'Explore a 3D surface'
              : sine
              ? 'Explore a sine wave'
              : 'Explore a 2D parabola',
          surface
              ? 'Rotate to see how z changes as x and y move away from zero.'
              : 'Pan or zoom to explore the curve.',
          icon: const Art('chart', height: 27),
        ),
        Panel(
          tint: true,
          child: Column(
            children: [
              SizedBox(
                height: 205,
                child: InteractiveViewer(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(replay),
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 650),
                    builder: (context, progress, _) => CustomPaint(
                      painter: EquationPainter(
                        surface,
                        sine,
                        angle,
                        progress,
                        state.graphDomain,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              Text(
                surface
                    ? 'z = x² + y²'
                    : sine
                    ? 'y = sin(x)'
                    : 'y = x²',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (surface) ...[
          const Text('Rotate surface'),
          Slider(
            value: angle,
            min: 0,
            max: 1.5,
            onChanged: (value) => setState(() => angle = value),
          ),
        ],
      ],
    );
  }
}

class EquationPainter extends CustomPainter {
  EquationPainter(
    this.surface,
    this.sine,
    this.angle,
    this.progress,
    this.domain,
  );
  final bool surface;
  final bool sine;
  final double angle;
  final double progress;
  final double domain;

  @override
  void paint(Canvas canvas, Size size) {
    final axes = Paint()
      ..color = muted
      ..strokeWidth = 1;
    final curve = Paint()
      ..color = orange
      ..strokeWidth = surface ? 1.2 : 2.8
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width * .5, size.height * (surface ? .75 : .79));
    canvas.drawLine(
      Offset(4, center.dy),
      Offset(size.width - 4, center.dy),
      axes,
    );
    canvas.drawLine(
      Offset(center.dx, 4),
      Offset(center.dx, size.height - 4),
      axes,
    );
    if (!surface) {
      final path = Path();
      for (int i = 0; i <= (64 * progress).round(); i++) {
        final x = -domain + 2 * domain * i / 64;
        final y = sine ? math.sin(x) : x * x / (domain * domain);
        final px = center.dx + x / domain * size.width * .44;
        final py =
            (sine ? size.height * .50 : center.dy) -
            y * size.height * (sine ? .31 : .64);
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(path, curve);
      return;
    }
    for (int row = 0; row <= 10; row++) {
      for (final swap in [false, true]) {
        final path = Path();
        for (int i = 0; i <= (20 * progress).round(); i++) {
          final u = -1 + row / 5;
          final v = -1 + i / 10;
          final x = swap ? v : u;
          final y = swap ? u : v;
          final a = x * math.cos(angle) - y * math.sin(angle);
          final b = x * math.sin(angle) + y * math.cos(angle);
          final px = center.dx + a * size.width * .31;
          final py =
              center.dy +
              b * size.height * .12 -
              (x * x + y * y) * size.height * .30;
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        canvas.drawPath(path, curve);
      }
    }
  }

  @override
  bool shouldRepaint(EquationPainter oldDelegate) =>
      oldDelegate.surface != surface ||
      oldDelegate.sine != sine ||
      oldDelegate.angle != angle ||
      oldDelegate.progress != progress ||
      oldDelegate.domain != domain;
}
