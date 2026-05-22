import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/config/app_secrets.dart';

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
      // Key not provided at build time — fall back gracefully.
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
      backgroundColor: const Color(0xFFA0E7E5), // Blue background
      appBar: AppBar(
        title: Text('Word of the Day',
            style: GoogleFonts.leagueSpartan(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFC77DFF),
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB5E8), // Pink box
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      word,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _speakWord,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('🔊 Hear Word'),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '📖 Definition:\n$definition',
                      style: const TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '📝 Example:\n$example',
                      style: const TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

