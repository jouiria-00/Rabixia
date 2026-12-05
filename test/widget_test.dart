import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabixia/app.dart';
import 'package:rabixia/data/demo_state.dart';
import 'package:rabixia/navigation/screen_catalog.dart';
import 'package:rabixia/shared/widgets.dart';

void size(WidgetTester tester, int width, int height) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> tap(WidgetTester tester, String text) async {
  final button = find.widgetWithText(AppButton, text);
  final target = button.evaluate().isNotEmpty
      ? button.last
      : find.text(text).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 380));
}

void main() {
  testWidgets('launch, onboarding, and practice', (tester) async {
    size(tester, 390, 780);
    await tester.pumpWidget(const RabixiaApp());
    await tester.pump(const Duration(milliseconds: 4200));
    await tester.pump(const Duration(milliseconds: 400));
    await tap(tester, 'Get Started');
    await tap(tester, 'Practice and improve my skills');
    await tap(tester, 'Continue');
    await tap(tester, '15 minutes');
    await tap(tester, 'Continue');
    await tap(tester, 'Maybe later');
    expect(find.text('Algebra Adventure'), findsOneWidget);
    await tap(tester, 'Practice');
    await tap(tester, 'x = 3');
    await tap(tester, 'Check Answer');
    expect(find.textContaining('Subtract 6'), findsOneWidget);
    await tap(tester, 'Try again');
    await tap(tester, 'x = 4');
    await tap(tester, 'Check Answer');
    expect(find.text('Correct!'), findsOneWidget);
    await tap(tester, 'Next Question');
    await tap(tester, 'Check Answer');
    await tap(tester, 'See results');
    expect(find.text('Great work!'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Algebra Adventure');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Lesson 4 of 8'), findsOneWidget);
    expect(find.text('Linear Equations'), findsOneWidget);
    expect(find.text('3x − 5 = 7'), findsOneWidget);
    await tap(tester, 'Lesson Notes');
    expect(find.text('Add 5 to both sides'), findsOneWidget);
    await tap(tester, 'Save lesson');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Profile');
    await tap(tester, 'Saved Lessons');
    await tester.pumpAndSettle();
    expect(find.text('Linear Equations'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Algebra Adventure'), findsOneWidget);
  });

  testWidgets('account validation, buying a note, and opening the reader', (
    tester,
  ) async {
    size(tester, 390, 780);
    await tester.pumpWidget(const RabixiaApp(initialRoute: '/account/sign-up'));
    await tap(tester, 'Create account');
    expect(find.text('Enter a valid email'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Demo Learner');
    await tester.enterText(fields.at(1), 'learner@example.com');
    await tester.enterText(fields.at(2), 'example123');
    await tap(tester, 'Create account');
    await tap(tester, 'Market');
    await tap(tester, 'Browse all notes');
    await tap(tester, 'Calculus I – Complete Lecture Notes');
    await tap(tester, 'Buy for EGP 50');
    await tap(tester, 'Confirm Purchase');
    await tap(tester, 'Open Notes');
    expect(find.text('Preview 1 of 2'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.text('Preview 2 of 2'), findsOneWidget);
  });

  testWidgets('mock scan goes through review and solution', (tester) async {
    size(tester, 390, 780);
    await tester.pumpWidget(const RabixiaApp(initialRoute: '/scan'));
    await tap(tester, 'Scan Equation');
    await tap(tester, 'Open demo camera');
    await tap(tester, 'Capture sample');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Recognized expression'), findsOneWidget);
    await tap(tester, 'Solve equation');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('x³ / 3 + C'), findsOneWidget);
  });

  testWidgets('every handoff route renders at phone sizes', (tester) async {
    const capture = bool.fromEnvironment('CAPTURE_SCREENS');
    const desktop = bool.fromEnvironment('CAPTURE_DESKTOP');
    const output = desktop ? 'build/desktop-captures' : 'build/phase2-captures';
    size(
      tester,
      desktop
          ? 1440
          : capture
          ? 390
          : 320,
      desktop
          ? 900
          : capture
          ? 780
          : 568,
    );
    if (capture) {
      await tester.runAsync(() async {
        for (final entry in {
          'Inter': 'assets/fonts/Inter-Regular.ttf',
          'Math': 'assets/fonts/STIXTwoMath-Regular.ttf',
          'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(entry.key)
            ..addFont(rootBundle.load(entry.value));
          await loader.load();
        }
        Directory(output).createSync(recursive: true);
      });
    }
    for (final info in screens) {
      if (desktop && ![3, 14, 28, 31, 86, 93].contains(info.number)) continue;
      final boundary = GlobalKey();
      final state = DemoState();
      if (info.route == '/lesson/saved') state.savedLessons.add(2);
      if (info.route.startsWith('/quiz')) state.mode = 'Quiz';
      if (info.route == '/agent/saved') {
        state.savedSolutions.addAll(['2x + 6 = 14', '∫ x² dx']);
      }
      if (info.route == '/market/search') state.search = 'Algebra';
      if (info.route.endsWith('/wrong-a') ||
          info.route.endsWith('/wrong-c') ||
          info.route.endsWith('/wrong-d')) {
        state.lives = 2;
      }
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: RabixiaApp(
            key: ValueKey(info.route),
            initialRoute: info.route,
            state: state,
            preview: true,
          ),
        ),
      );
      await tester.pump();
      if (capture) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 42));
        });
      }
      await tester.pump(const Duration(milliseconds: 750));
      if (capture) await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: info.route);
      if (capture) {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final name = info.number.toString().padLeft(3, '0');
          File(
            '$output/$name.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    }
  });
}
