/// Data model for a quality analysis report tied to a signal.
class QualityCheck {
  final String name;
  final String description;
  final bool passed;
  final String? detail;
  final double? value;
  final double? maxValue;
  final String? unit;

  const QualityCheck({
    required this.name,
    required this.description,
    required this.passed,
    this.detail,
    this.value,
    this.maxValue,
    this.unit,
  });
}

class QualityReport {
  final String coinSymbol;
  final double overallScore; // 0.0 to 100.0
  final List<QualityCheck> checks;
  final DateTime evaluatedAt;

  const QualityReport({
    required this.coinSymbol,
    required this.overallScore,
    required this.checks,
    required this.evaluatedAt,
  });

  /// Number of checks that passed.
  int get passedCount => checks.where((c) => c.passed).length;

  /// Number of checks that failed.
  int get failedCount => checks.where((c) => !c.passed).length;

  /// Quality tier: Low (<40), Medium (40-70), High (>70).
  String get tier {
    if (overallScore >= 70) return 'High';
    if (overallScore >= 40) return 'Medium';
    return 'Low';
  }
}
