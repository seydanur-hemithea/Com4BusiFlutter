import 'package:flutter/material.dart';
import '../models/ai_analysis_result.dart';
import '../services/api_service.dart';

class AnalysisScreen extends StatefulWidget {
  final String participantId;

  const AnalysisScreen({Key? key, required this.participantId}) : super(key: key);

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  late Future<AiAnalysisResult?> _analysisFuture;

  @override
  void initState() {
    super.initState();
    // İstek sadece bir kez initState anında başlatılır
    _analysisFuture = ApiService.getAnalysisResult(widget.participantId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Performans & AI Analizi"),
        automaticallyImplyLeading: false, // Geri butonunu kaldırır
      ),
      body: FutureBuilder<AiAnalysisResult?>(
        future: _analysisFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Yapay zeka performansınızı analiz ediyor..."),
                ],
              ),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  const Text("Analiz verisi alınamadı."),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _analysisFuture = ApiService.getAnalysisResult(widget.participantId);
                      });
                    },
                    child: const Text("Tekrar Dene"),
                  )
                ],
              ),
            );
          }

          final result = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Başarı / Skor Kartı
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          "%${result.overallScore}",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: result.overallScore >= 75 ? Colors.green : Colors.orange,
                          ),
                        ),
                        const Text(
                          "Genel Başarı Puanı",
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star, color: Colors.amber),
                            const SizedBox(width: 8),
                            Text(
                              "Baskın Alan: ${result.primarySkill}",
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Mülakat Durum Kartı
                Card(
                  color: result.isEligibleForInterview ? Colors.green.shade50 : Colors.red.shade50,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(
                          result.isEligibleForInterview ? Icons.check_circle : Icons.cancel,
                          color: result.isEligibleForInterview ? Colors.green : Colors.red,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            result.isEligibleForInterview
                                ? "Tebrikler! Mülakat barajını geçtiniz."
                                : "Mülakat barajının altında kaldınız.",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: result.isEligibleForInterview ? Colors.green.shade900 : Colors.red.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // AI Feedback Metni
                const Text(
                  "Yapay Zeka Değerlendirmesi",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    result.feedbackSummary,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}