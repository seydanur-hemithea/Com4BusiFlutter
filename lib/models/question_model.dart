class QuestionModel {
  final int id;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String category;

  QuestionModel({
    required this.id,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.category,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      
      // Hem C# API (camelCase / PascalCase) hem de direkt Supabase (snake_case) yapısını destekler
      questionText: json['questionText'] ?? json['QuestionText'] ?? json['question_text'] ?? '',
      optionA: json['optionA'] ?? json['OptionA'] ?? json['option_a'] ?? '',
      optionB: json['optionB'] ?? json['OptionB'] ?? json['option_b'] ?? '',
      optionC: json['optionC'] ?? json['OptionC'] ?? json['option_c'] ?? '',
      optionD: json['optionD'] ?? json['OptionD'] ?? json['option_d'] ?? '',
      category: json['category'] ?? json['Category'] ?? '',
    );
  }
}