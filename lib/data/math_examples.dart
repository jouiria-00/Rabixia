class MathAnswer {
  const MathAnswer(this.expression, this.steps, this.result);
  final String expression;
  final List<String> steps;
  final String result;
}

MathAnswer? solveExample(String input) {
  final text = input
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAll('−', '-');
  if (['∫x²dx', '∫x^2dx', 'intx^2dx', 'integralex2'].contains(text)) {
    return const MathAnswer('∫ x² dx', [
      'Apply the power rule for integrals.',
      'Raise the exponent from 2 to 3, divide by 3, and add a constant.',
    ], 'x³ / 3 + C');
  }
  final parts = RegExp(r'^([+-]?\d*)x([+-]\d+)?=(-?\d+)$').firstMatch(text);
  if (parts == null) return null;
  final coefficient = parts[1]!;
  final a = coefficient.isEmpty || coefficient == '+'
      ? 1
      : coefficient == '-'
      ? -1
      : int.tryParse(coefficient);
  final b = int.tryParse(parts[2] ?? '0');
  final c = int.tryParse(parts[3]!);
  if (a == null || a == 0 || b == null || c == null) return null;
  final n = c - b;
  final answer = n % a == 0 ? '${n ~/ a}' : '$n / $a';
  return MathAnswer(input, [
    if (b > 0)
      'Subtract $b from both sides.'
    else if (b < 0)
      'Add ${-b} to both sides.',
    if (a != 1) 'Divide both sides by $a.',
    'Substitute the answer into the original equation to check it.',
  ], 'x = $answer');
}
