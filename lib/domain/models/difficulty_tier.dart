/// Five difficulty categories supported in Number Quest.
enum DifficultyTier {
  easy(
    displayName: 'Easy',
    operatorsSummary: '+, -',
    description: 'Addition & subtraction with small numbers',
    stripsRange: '6–8 strips',
    totalLevels: 50,
  ),
  medium(
    displayName: 'Medium',
    operatorsSummary: '+, -, ×',
    description: 'Introduces multiplication with moderate numbers',
    stripsRange: '8–10 strips',
    totalLevels: 50,
  ),
  hard(
    displayName: 'Hard',
    operatorsSummary: '+, -, ×, ÷',
    description: 'All 4 operators with exact division & decoys',
    stripsRange: '10–12 strips',
    totalLevels: 50,
  ),
  expert(
    displayName: 'Expert',
    operatorsSummary: '+, -, ×, ÷',
    description: 'Dense intersections with higher blank ratio',
    stripsRange: '12–14 strips',
    totalLevels: 50,
  ),
  extra(
    displayName: 'Extra',
    operatorsSummary: 'All Operators',
    description: 'Advanced challenge grids with strict verification',
    stripsRange: 'Complex grids',
    totalLevels: 25,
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
