/// Three difficulty categories supported in Number Quest.
enum DifficultyTier {
  easy(
    displayName: 'Easy',
    operatorsSummary: '+, -',
    description: 'Addition & subtraction with small numbers',
    stripsRange: '2–3 strips',
    totalLevels: 200,
  ),
  medium(
    displayName: 'Medium',
    operatorsSummary: '+, -, ×, ÷',
    description: 'Connected equation networks with gaps & shared cells',
    stripsRange: '3–7 strips',
    totalLevels: 225,
  ),
  hard(
    displayName: 'Hard',
    operatorsSummary: '+, -, ×, ÷',
    description:
        'Complex interconnected crossword layouts with multi-step deduction',
    stripsRange: '4–8 strips',
    totalLevels: 125,
  );

  const DifficultyTier({
    required this.displayName,
    required this.operatorsSummary,
    required this.description,
    required this.stripsRange,
    required this.totalLevels,
  });

  final String displayName;
  final String operatorsSummary;
  final String description;
  final String stripsRange;
  final int totalLevels;
}
