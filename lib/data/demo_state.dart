import 'package:flutter/material.dart';
import 'mock_repository.dart';

class DemoState extends ChangeNotifier {
  final data = const MockRepository();
  String name = 'Mostafa Mahmoud';
  String email = 'mostafa@example.com';
  String goal = 'Build a strong math foundation';
  int pace = 10;
  String reminderTime = '6:00 PM';
  bool reminders = true;
  bool sound = true;
  bool dark = false;
  bool readNotifications = false;
  bool lessonComplete = false;
  int lessonIndex = 2;
  int get currentLessonIndex => lessonComplete ? 3 : 2;
  final savedLessons = <int>{};
  bool challengeComplete = false;
  int xp = 1240;
  int stars = 340;
  int lives = 3;
  String mode = 'Practice';
  String expression = '∫ x² dx';
  String agentQuestion = '2x + 6 = 14';
  String graphInput = 'z = x² + y²';
  bool graph3d = true;
  double graphDomain = 2;
  int noteIndex = 0;
  String topic = 'Calculus';
  String search = '';
  String uploadTitle = '';
  String uploadDescription = '';
  String uploadCategory = 'Algebra';
  int uploadPrice = 20;
  bool pdfSelected = false;
  int listingIndex = 0;
  final library = <int>{};
  final favorites = <int>{};
  final savedSolutions = <String>[];
  final listings = <StudyNote>[
    const StudyNote('Algebra mock exam', 'Algebra', 'Exams', 12, 20, 'New'),
    const StudyNote('Limits revision sheet', 'Calculus', 'Notes', 6, 0, 'New'),
  ];

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void begin(String value) {
    update(() {
      mode = value;
      lives = 3;
    });
  }

  void reward() => update(() {
    xp += 20;
    stars += 2;
  });
  void keepSolution(String value) => update(() {
    if (!savedSolutions.contains(value)) savedSolutions.add(value);
  });
  void obtain(int index) => update(() => library.add(index));
}
