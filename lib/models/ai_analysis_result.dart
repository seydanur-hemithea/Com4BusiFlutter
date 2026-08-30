class AiAnalysisResult {
  final String primarySkill;
  final String feedbackSummary;
  final bool isEligibleForInterview;
  final int overallScore;

  AiAnalysisResult({
    required this.primarySkill,
    required this.feedbackSummary,
    required this.isEligibleForInterview,
    required this.overallScore,
  });

  factory AiAnalysisResult.fromJson(Map<String, dynamic> json) {
    return AiAnalysisResult(
      primarySkill: json['primarySkill'] ?? '',
      feedbackSummary: json['feedbackSummary'] ?? '',
      isEligibleForInterview: json['isEligibleForInterview'] ?? false,
      overallScore: json['overallScore'] ?? 0,
    );
  }
}