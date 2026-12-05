import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'theme.dart';
import 'widgets.dart';

@Preview(name: 'Rabixia shared controls', size: Size(390, 460))
Widget sharedControlsPreview() => MaterialApp(
  theme: rabixiaTheme(Brightness.light),
  home: AppPage(
    title: 'Reusable widgets',
    children: [
      const Intro(
        'Practice your skills',
        'Buttons and cards used across Rabixia.',
      ),
      const AppRow(
        'Lesson Notes',
        detail: 'Solving Equations',
        icon: Art('path', height: 24),
      ),
      AppButton('Continue', () {}),
    ],
  ),
);
