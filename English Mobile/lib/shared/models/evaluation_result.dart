class EvaluationResult {
  final int score1;
  final int score2;
  final int score3;
  final List<String> feedback;
  final String improvedText;

  const EvaluationResult({
    required this.score1,
    required this.score2,
    required this.score3,
    required this.feedback,
    required this.improvedText,
  });

  factory EvaluationResult.fromJson(Map<String, dynamic> json) {
    return EvaluationResult(
      score1: (json['score1'] ?? 0) as int,
      score2: (json['score2'] ?? 0) as int,
      score3: (json['score3'] ?? 0) as int,
      feedback: List<String>.from(json['feedback'] ?? const <String>[]),
      improvedText: (json['improvedText'] ?? '') as String,
    );
  }
}
