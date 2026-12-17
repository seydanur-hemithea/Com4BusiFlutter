import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question_model.dart';
import '../models/ai_analysis_result.dart';

class ApiService {
  static const String baseUrl = "https://hemitheasoftware.duckdns.org/api/Quiz";

static Future<String?> registerParticipant({
  required String firstName,
  required String lastName,
  required String email,
  required String phoneNumber,
}) async {
  try {
    String fullName = "$firstName $lastName";

    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'fullName': fullName,
        'email': email,
        'phone': phoneNumber,
        'createdAt': DateTime.now().toIso8601String(),
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['id']?.toString(); // Sadece participantId dönüyoruz
    }
  } catch (e) {
    print("Kayıt hatası: $e");
  }
  return null;
}
  // 2. Cevap Gönderme (SubmitAnswer)
  static Future<bool> submitAnswer({
  required String participantId,
  required int questionId,
  required String selectedOption,
  required int responseTimeMs,
}) async {
  try {
    final response = await http.post(
      Uri.parse('https://hemitheasoftware.duckdns.org/api/Quiz/submit-answer'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'participantId': participantId,
        'questionId': questionId,
        'selectedOption': selectedOption,
        'responseTimeMs': responseTimeMs,
      }),
    ).timeout(const Duration(seconds: 50));

    return response.statusCode == 200;
  } catch (e) {
    print("Submit Answer Hatası: $e");
    return false;
  }
}
  // 3. AI Analiz Sonucunu Alma (GetAnalysisResult)
 static Future<AiAnalysisResult?> getAnalysisResult(String participantId) async {
  try {
    print("[FLUTTER LOG] Yapay zeka analizi isteniyor... ParticipantID: $participantId");

    final response = await http.get(
      Uri.parse('https://hemitheasoftware.duckdns.org/api/Quiz/analyze-result/$participantId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 50));

    print("[FLUTTER LOG] Analiz Status Code: ${response.statusCode}");
    print("[FLUTTER LOG] Analiz Yanıtı: ${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return AiAnalysisResult.fromJson(data);
    } else {
      print("Analiz alma başarısız. Status: ${response.statusCode}");
      return null;
    }
  } catch (e) {
    print("Analiz Alma Hatası: $e");
    return null;
  }
}
  static Future<List<QuestionModel>> getQuestions({int retry = 1}) async {
  try {
    print("[FLUTTER LOG] /api/Quiz/questions isteği atılıyor...");

    final response = await http.get(
      Uri.parse('https://hemitheasoftware.duckdns.org/api/Quiz/questions'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 50)); // Cold start ve ağ gecikmesi için 40s yaptık

    print("[FLUTTER LOG] Status Code: ${response.statusCode}");
    print("[FLUTTER LOG] Body: ${response.body}");

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((q) => QuestionModel.fromJson(q)).toList();
    }
  } catch (e) {
    print("Soru çekme hatası: $e");
  }
  if (retry > 0) {
    print("[FLUTTER LOG] İlk deneme boş/hatalı döndü, 1sn sonra otomatik tekrar deneniyor...");
    await Future.delayed(const Duration(seconds: 1));
    return getQuestions(retry: retry - 1);
  }
  return [];
}

}
