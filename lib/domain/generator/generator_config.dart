import '../models/difficulty_tier.dart';
import 'grid_template.dart';

/// Configuration parameters governing puzzle generation for a specific difficulty tier.
class GeneratorConfig {
  final DifficultyTier tier;
  final List<GridTemplate> templates;
  final List<String> allowedOperators;
  final int minOperand;
  final int maxOperand;
  final int maxResult;
  final int targetBlanks;
  final int targetDecoys;
  final int maxAttempts;

  const GeneratorConfig({
    required this.tier,
    required this.templates,
    required this.allowedOperators,
    required this.minOperand,
    required this.maxOperand,
    required this.maxResult,
    required this.targetBlanks,
    required this.targetDecoys,
    this.maxAttempts = 50,
  });

  /// Factory for Easy difficulty: 2–3 strips, addition and subtraction only, small numbers.
  factory GeneratorConfig.easy({int targetBlanks = 1, int targetDecoys = 1}) {
    return GeneratorConfig(
      tier: DifficultyTier.easy,
      templates: const [
        GridTemplate.cross2,
        GridTemplate.cross2Alt,
        GridTemplate.ladder3,
        GridTemplate.doubleV3,
      ],
      allowedOperators: const ['+', '-'],
      minOperand: 1,
      maxOperand: 20,
      maxResult: 40,
      targetBlanks: targetBlanks,
      targetDecoys: targetDecoys,
      maxAttempts: 60,
    );
  }

  /// Factory for Medium difficulty: 5–7 connected strips, all 4 operators with exact division,
  /// irregular crossword layout with gaps between equation groups.
  factory GeneratorConfig.medium({int targetBlanks = 3, int targetDecoys = 2}) {
    return GeneratorConfig(
      tier: DifficultyTier.medium,
      templates: const [
        GridTemplate.mediumTwinLoops6,
        GridTemplate.mediumStaggered7,
        GridTemplate.irregularCross5,
        GridTemplate.doubleCross5,
        GridTemplate.grid5,
        ...GridTemplate.branchingMediumTemplates,
      ],
      allowedOperators: const ['+', '-', 'x', '/'],
      minOperand: 1,
      maxOperand: 30,
      maxResult: 60,
      targetBlanks: targetBlanks,
      targetDecoys: targetDecoys,
      maxAttempts: 100,
    );
  }

  /// Factory for Hard difficulty: 6–8 dense interconnected crossword strips, all 4 operators with exact division.
  factory GeneratorConfig.hard({int targetBlanks = 4, int targetDecoys = 3}) {
    return GeneratorConfig(
      tier: DifficultyTier.hard,
      templates: const [
        GridTemplate.dense6,
        GridTemplate.staggered6,
        GridTemplate.mediumStaggered7,
        GridTemplate.doubleCross5,
        ...GridTemplate.branchingHardTemplates,
      ],
      allowedOperators: const ['+', '-', 'x', '/'],
      minOperand: 1,
      maxOperand: 50,
      maxResult: 100,
      targetBlanks: targetBlanks,
      targetDecoys: targetDecoys,
      maxAttempts: 120,
    );
  }

  /// Resolves the default [GeneratorConfig] for a given [DifficultyTier].
  factory GeneratorConfig.forTier(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.easy:
        return GeneratorConfig.easy();
      case DifficultyTier.medium:
        return GeneratorConfig.medium();
      case DifficultyTier.hard:
        return GeneratorConfig.hard();
    }
  }
}
