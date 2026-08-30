import 'package:competition_for_business/models/question_model.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'quiz_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  String? _registeredParticipantId;
  bool _isRegistered = false;

  // 1. ADIM: Sadece Kayıt İşlemi
  Future<void> _handleRegisterOnly() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final String? participantId = await ApiService.registerParticipant(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (participantId != null && participantId.isNotEmpty) {
      setState(() {
        _registeredParticipantId = participantId;
        _isRegistered = true; // Kayıt tamamlandı, butonu "Yarışmaya Başla" moduna geçir
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kayıt başarılı! Şimdi "Yarışmaya Başla" butonuna basabilirsiniz.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kayıt oluşturulamadı, lütfen tekrar deneyin.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 2. ADIM: Butona Basıldığında Soruları Getirip Yarışmayı Başlatma
  Future<void> _startQuiz() async {
    if (_registeredParticipantId == null) return;

    setState(() => _isLoading = true);

    print("[LOG] Kullanıcı 'Yarışmaya Başla' butonuna bastı, /questions çağrılıyor...");
    List<QuestionModel> questions = await ApiService.getQuestions();

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (questions.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            participantId: _registeredParticipantId!,
            questions: questions,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sorular yüklenemedi. Lütfen tekrar "Yarışmaya Başla" butonuna basın.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.quiz_outlined,
                    size: 80,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Competition for Business",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isRegistered
                        ? "Kaydınız alındı. Yarışmayı başlatmak için aşağıdaki butona tıklayın."
                        : "Yarışmaya başlamak için bilgilerinizi girin",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),

                  // Ad Alanı
                  TextFormField(
                    controller: _firstNameController,
                    enabled: !_isRegistered, // Kayıttan sonra form alanları kilitlenir
                    decoration: const InputDecoration(
                      labelText: "Ad",
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? "Ad alanı zorunludur" : null,
                  ),
                  const SizedBox(height: 16),

                  // Soyad Alanı
                  TextFormField(
                    controller: _lastNameController,
                    enabled: !_isRegistered,
                    decoration: const InputDecoration(
                      labelText: "Soyad",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? "Soyad alanı zorunludur" : null,
                  ),
                  const SizedBox(height: 16),

                  // E-posta Alanı
                  TextFormField(
                    controller: _emailController,
                    enabled: !_isRegistered,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "E-posta",
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return "E-posta alanı zorunludur";
                      if (!value.contains('@') || !value.contains('.')) return "Geçerli bir e-posta girin";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Telefon Numarası Alanı
                  TextFormField(
                    controller: _phoneController,
                    enabled: !_isRegistered,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Telefon Numarası",
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? "Telefon alanı zorunludur" : null,
                  ),
                  const SizedBox(height: 24),

                  // Dinamik Buton (Kayıt Ol / Yarışmaya Başla)
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : (_isRegistered ? _startQuiz : _handleRegisterOnly),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRegistered ? Colors.green : Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _isRegistered ? "Yarışmaya Başla" : "Kayıt Ol",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}