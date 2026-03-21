// lib/result_model.dart

class AnalysisResult {
  final int matchScore;
  final List<String> strengths;
  final List<String> missingSkills;
  final List<String> suggestions;

  const AnalysisResult({
    required this.matchScore,
    required this.strengths,
    required this.missingSkills,
    required this.suggestions,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      matchScore: _parseInt(json['match_score']),
      strengths: _parseList(json['strengths']),
      missingSkills: _parseList(json['missing_skills']),
      suggestions: _parseList(json['suggestions']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.clamp(0, 100);
    if (value is double) return value.clamp(0.0, 100.0).toInt();
    if (value is String) return int.tryParse(value)?.clamp(0, 100) ?? 0;
    return 0;
  }

  static List<String> _parseList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    }
    return [];
  }

  /// Score label and color info
  String get scoreLabel {
    if (matchScore >= 80) return 'Excellent Match';
    if (matchScore >= 60) return 'Good Match';
    if (matchScore >= 40) return 'Fair Match';
    return 'Low Match';
  }

  /// Returns a value 0.0–1.0 for progress indicators
  double get scorePercent => matchScore / 100.0;
}
