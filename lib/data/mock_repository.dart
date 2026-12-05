class Lesson {
  const Lesson(this.title, this.detail);
  final String title;
  final String detail;
}

class LessonExample {
  const LessonExample(this.equations, this.steps, this.check);
  final List<String> equations;
  final List<Lesson> steps;
  final String check;
}

class Question {
  const Question(this.equation, this.choices, this.correct, this.hint);
  final String equation;
  final List<String> choices;
  final int correct;
  final String hint;
}

class StudyNote {
  const StudyNote(
    this.title,
    this.topic,
    this.kind,
    this.pages,
    this.price,
    this.rating, {
    this.author = 'Halla Mohamed',
  });
  final String title;
  final String topic;
  final String kind;
  final int pages;
  final int price;
  final String rating;
  final String author;
  String get priceLabel => price == 0 ? 'Free' : 'EGP $price';
}

class Rank {
  const Rank(this.name, this.xp);
  final String name;
  final int xp;
}

class MockRepository {
  const MockRepository();
  final lessons = const [
    Lesson('Introduction to Algebra', 'Complete'),
    Lesson('Variables & Expressions', 'Complete'),
    Lesson('Solving Equations', 'Current lesson'),
    Lesson('Linear Equations', 'Locked'),
    Lesson('Word Problems', 'Locked'),
  ];
  final questions = const [
    Question(
      '2x + 6 = 14',
      ['x = 3', 'x = 4', 'x = 5', 'x = 6'],
      1,
      'Subtract 6 from both sides. Then divide by 2.',
    ),
    Question(
      '3x − 5 = 7',
      ['x = 3', 'x = 4', 'x = 5', 'x = 6'],
      1,
      'Add 5 to both sides. Then divide by 3.',
    ),
  ];
  final lessonExamples = const [
    LessonExample(
      ['x + 3 = 8', 'x = 8 − 3', 'x = 5'],
      [
        Lesson('Find the unknown', 'The letter x stands for a number.'),
        Lesson('Subtract 3', 'Subtract 3 from both sides to isolate x.'),
        Lesson('Simplify', 'The missing number is 5.'),
      ],
      '5 + 3 = 8',
    ),
    LessonExample(
      ['2x + 3, x = 4', '2(4) + 3', '8 + 3 = 11'],
      [
        Lesson('Read the expression', '2x means 2 multiplied by x.'),
        Lesson('Substitute for x', 'Replace x with 4.'),
        Lesson('Evaluate', 'Multiply first, then add 3.'),
      ],
      '2(4) + 3 = 11',
    ),
    LessonExample(
      ['2x + 6 = 14', '2x = 8', 'x = 4'],
      [
        Lesson(
          'Start with the equation',
          'Both sides have the same value. We want x on its own.',
        ),
        Lesson(
          'Subtract 6 from both sides',
          'The same operation keeps the two sides balanced.',
        ),
        Lesson(
          'Divide both sides by 2',
          'This leaves x by itself. Check your answer in the starting equation.',
        ),
      ],
      '2(4) + 6 = 14',
    ),
    LessonExample(
      ['3x − 5 = 7', '3x = 12', 'x = 4'],
      [
        Lesson(
          'Start with the equation',
          'Find the value of x that balances both sides.',
        ),
        Lesson(
          'Add 5 to both sides',
          'Adding 5 cancels the subtraction on the left.',
        ),
        Lesson('Divide both sides by 3', 'Divide 12 by 3 to find x.'),
      ],
      '3(4) − 5 = 7',
    ),
  ];
  final notes = const [
    StudyNote(
      'Calculus I – Complete Lecture Notes',
      'Calculus',
      'Notes',
      42,
      50,
      '4.9',
    ),
    StudyNote(
      'Algebra – Summary & Cheat Sheet',
      'Algebra',
      'Summaries',
      18,
      25,
      '4.8',
    ),
    StudyNote(
      'Differential Equations – Solved Examples',
      'Calculus',
      'Exams',
      36,
      40,
      '4.9',
    ),
    StudyNote('Algebra quick guide', 'Algebra', 'Summaries', 8, 0, '4.8'),
    StudyNote('Geometry review notes', 'Geometry', 'Notes', 15, 0, '4.7'),
    StudyNote('Statistics practice exam', 'Statistics', 'Exams', 12, 15, '4.8'),
    StudyNote('Discrete math summary', 'Discrete', 'Summaries', 20, 20, '4.7'),
  ];
  final categories = const [
    'Calculus',
    'Algebra',
    'Geometry',
    'Statistics',
    'Discrete',
    'More',
  ];
  final ranks = const [
    Rank('Mostafa', 1240),
    Rank('Yasmine', 1105),
    Rank('Ahmed', 980),
    Rank('Farah', 920),
    Rank('Rana', 880),
    Rank('Jouiria', 760),
  ];
}
