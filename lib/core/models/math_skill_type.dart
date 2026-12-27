enum MathSkillType {
  additionSubtraction,
  multiplicationDivision,
  multiplicationTables,
  squares,
  squareRoots,
  percentages,
  fractionsDecimals,
  missingNumbers,
  bodmas,
  ratiosProportions,
  averages,
  powersExponents,
  mentalShortcuts;

  String get displayName {
    switch (this) {
      case MathSkillType.additionSubtraction:
        return 'Addition & Subtraction';
      case MathSkillType.multiplicationDivision:
        return 'Multiplication & Division';
      case MathSkillType.multiplicationTables:
        return 'Times Tables (1–20)';
      case MathSkillType.squares:
        return 'Squares (1–30)';
      case MathSkillType.squareRoots:
        return 'Square Roots';
      case MathSkillType.percentages:
        return 'Percentages';
      case MathSkillType.fractionsDecimals:
        return 'Fractions & Decimals';
      case MathSkillType.missingNumbers:
        return 'Missing Numbers';
      case MathSkillType.bodmas:
        return 'BODMAS Order of Operations';
      case MathSkillType.ratiosProportions:
        return 'Ratios & Proportions';
      case MathSkillType.averages:
        return 'Averages';
      case MathSkillType.powersExponents:
        return 'Powers & Exponents';
      case MathSkillType.mentalShortcuts:
        return 'Mental Math Shortcuts';
    }
  }

  /// Minimum level required before this skill is introduced in the knowledge pool
  int get unlockLevelRequirement {
    switch (this) {
      case MathSkillType.additionSubtraction:
        return 1;
      case MathSkillType.multiplicationDivision:
        return 5;
      case MathSkillType.multiplicationTables:
        return 10;
      case MathSkillType.squares:
        return 20;
      case MathSkillType.squareRoots:
        return 30;
      case MathSkillType.percentages:
        return 40;
      case MathSkillType.fractionsDecimals:
        return 50;
      case MathSkillType.missingNumbers:
        return 65;
      case MathSkillType.bodmas:
        return 80;
      case MathSkillType.ratiosProportions:
        return 100;
      case MathSkillType.averages:
        return 120;
      case MathSkillType.powersExponents:
        return 140;
      case MathSkillType.mentalShortcuts:
        return 160;
    }
  }
}
