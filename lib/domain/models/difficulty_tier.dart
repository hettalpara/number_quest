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
    operatorsSummary: '+, -, ×',
    description: 'Introduces multiplication with moderate numbers',
    stripsRange: '3–4 strips',
    totalLevels: 200,
  ),
  hard(
    displayName: 'Hard',
    operatorsSummary: '+, -, ×, ÷',
    description: 'Interconnected crossword grids with all 4 operators & decoys',
    stripsRange: '5–6 strips',
    totalLevels: 100,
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
