import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/config/app_secrets.dart';
import '../../../core/theme/ds.dart';

class WordOfTheDayPage extends StatefulWidget {
  const WordOfTheDayPage({super.key});

  @override
  State<WordOfTheDayPage> createState() => _WordOfTheDayPageState();
}

class _WordOfTheDayPageState extends State<WordOfTheDayPage> {
  String word = '';
  String definition = '';
  String example = '';
  bool isLoading = false;

  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }
    });
    _loadWordOfTheDay();
  }

  Future<void> _loadWordOfTheDay() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T').first;
    final cacheKey = 'word_of_the_day_$today';

    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final data = jsonDecode(cached);
      setState(() {
        word = data['word'];
        definition = data['definition'];
        example = data['example'];
        isLoading = false;
      });
      return;
    }

    final fetchedWord = await _fetchRandomWord();

    final defResponse = await http.get(
      Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$fetchedWord'),
    );

    if (defResponse.statusCode == 200) {
      final List<dynamic> arr = jsonDecode(defResponse.body);
      final Map<String, dynamic> data = arr.isNotEmpty ? arr[0] : {};

      final meanings = (data['meanings'] as List<dynamic>?) ?? [];
      String defText = 'No definition available.';
      String exampleText = 'No example available.';
      if (meanings.isNotEmpty) {
        final defList = (meanings[0]['definitions'] as List<dynamic>?) ?? [];
        if (defList.isNotEmpty) {
          final defObj = defList[0] as Map<String, dynamic>;
          defText = defObj['definition'] ?? defText;
          exampleText = defObj['example'] ?? exampleText;
        }
      }

      setState(() {
        word = data['word'] ?? fetchedWord;
        definition = defText;
        example = exampleText;
        isLoading = false;
      });

      await prefs.setString(
        cacheKey,
        jsonEncode({
          'word': word,
          'definition': definition,
          'example': example,
        }),
      );
    } else {
      setState(() {
        word = 'Unavailable';
        definition = '';
        example = '';
        isLoading = false;
      });
    }
  }

  Future<String> _fetchRandomWord() async {
    final apiKey = AppSecrets.wordnikApiKey;
    if (apiKey.isEmpty) {
      return 'serendipity';
    }
    final response = await http.get(
      Uri.parse('https://api.wordnik.com/v4/words.json/randomWord?api_key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['word'] ?? 'unknown';
    } else {
      return 'unknown';
    }
  }

  Future<void> _speakWord() async {
    await flutterTts.setLanguage('en-IN');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(word);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBarWidget(title: 'Word of the Day'),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Hero word card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFCCF5F2), Color(0xFFFEF3C7)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.glow(AppColors.teal),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: AppColors.teal, size: 30),
                    ),
                    const SizedBox(height: 16),
                    AppPill("Today's Word", bg: AppColors.tealLight, fg: AppColors.teal, icon: Icons.calendar_today_rounded),
                    const SizedBox(height: 14),
                    Text(
                      word,
                      style: AppText.head(38, color: AppColors.ink),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _speakWord,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.teal,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          boxShadow: AppShadows.glow(AppColors.teal),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.volume_up_rounded, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text('Hear it', style: AppText.head(14, color: Colors.white)),
                        ]),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 20),
                // Definition card
                _infoCard(
                  icon: Icons.menu_book_rounded,
                  color: AppColors.purple,
                  label: 'Definition',
                  content: definition,
                ),
                const SizedBox(height: 14),
                // Example card
                _infoCard(
                  icon: Icons.format_quote_rounded,
                  color: AppColors.gold,
                  label: 'Example',
                  content: example,
                ),
                const SizedBox(height: 28),
                // Refresh button
                AppOutlineBtn(
                  label: 'Load New Word',
                  icon: Icons.refresh_rounded,
                  color: AppColors.teal,
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final today = DateTime.now().toIso8601String().split('T').first;
                    await prefs.remove('word_of_the_day_$today');
                    _loadWordOfTheDay();
                  },
                ),
                const SizedBox(height: 32),
              ]),
            ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required Color color,
    required String label,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: AppShadows.soft,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AppIconBox(icon, color: color, size: 18, padding: 9),
          const SizedBox(width: 10),
          Text(label, style: AppText.head(14, color: color)),
        ]),
        const SizedBox(height: 12),
        Text(content, style: AppText.body(15, color: AppColors.ink)),
      ]),
    );
  }
}
