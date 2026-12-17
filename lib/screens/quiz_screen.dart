import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/api_service.dart';
import 'analysis_screen.dart';

class QuizScreen extends StatefulWidget {
  final String participantId;
  final List<QuestionModel> questions;

  const QuizScreen({
    Key? key,
    required this.participantId,
    required this.questions,
  }) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<Future<bool>> _pendingSubmissions = [];
  int _currentIndex = 0;
  Timer? _timer;
  int _secondsRemaining = 30; // Her soru için 30 saniye
  int _startTimeMs = 0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsRemaining = 30;
    _startTimeMs = DateTime.now().millisecondsSinceEpoch;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        if (mounted) {
          setState(() {
            _secondsRemaining--;
          });
        }
      } else {
        // Süre bittiğinde boş yanıt gönderip sonraki soruya geç
        _handleOptionSelect('');
      }
    });
  }

  Future<void> _handleOptionSelect(String selectedOption) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    _timer?.cancel();
    final endTimeMs = DateTime.now().millisecondsSinceEpoch;
    final responseTimeMs = endTimeMs - _startTimeMs;

    final currentQuestion = widget.questions[_currentIndex];

    // Backend'e cevabı gönder (Hata alsa dahi akışı tıkamasın)
    try {
      _pendingSubmissions.add(ApiService.submitAnswer(
        participantId: widget.participantId,
        questionId: currentQuestion.id,
        selectedOption: selectedOption,
        responseTimeMs: responseTimeMs,
      ));
    } catch (e) {
      print("Yanıt gönderme uyarısı: $e");
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // Sonraki soruya geç veya testi bitir
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _startTimer();
    } else {
      // Test bitti -> AI Analiz Ekranına Yönlendir
      await Future.wait(_pendingSubmissions).catchError((_) => <bool>[]);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisScreen(participantId: widget.participantId),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text("Soru ${_currentIndex + 1} / ${widget.questions.length}"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6.0),
          child: LinearProgressIndicator(
            value: (_currentIndex + 1) / widget.questions.length,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
          ),
        ),
      ),
      // SingleChildScrollView ve SafeArea ekleyerek overflow hatasını kesin olarak çözüyoruz
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Geri Sayım Sayacı Kartı
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text(question.category),
                    backgroundColor: Colors.indigo.shade50,
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _secondsRemaining <= 5 ? Colors.red : Colors.indigo,
                    child: Text(
                      '$_secondsRemaining',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Soru Metni
              Text(
                question.questionText,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Şıklar
              _buildOptionButton("A", question.optionA),
              _buildOptionButton("B", question.optionB),
              _buildOptionButton("C", question.optionC),
              _buildOptionButton("D", question.optionD),
              
              if (_isSubmitting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(String key, String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _isSubmitting ? null : () => _handleOptionSelect(key),
        child: Text(
          "$key) $text",
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
      ),
    );
  }
}