import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WordOfTheDayPage extends StatefulWidget {
  const WordOfTheDayPage({super.key});

  @override
  State<WordOfTheDayPage> createState() => _WordOfTheDayPageState();
}

class _WordOfTheDayPageState extends State<WordOfTheDayPage> {
  final Map<String, Map<String, dynamic>> levelFilterMap = {
    'Easy': {'minCorpusCount': 5000, 'maxLength': 5},
    'Medium': {'minCorpusCount': 1000, 'minLength': 6, 'maxLength': 8},
    'Hard': {'minCorpusCount': 100, 'minLength': 9},
  };

  String selectedLevel = 'Easy';
  String word = '';
  String definition = '';
  String example = '';
  bool isLoading = false;

  final String apiKey = 'gbjf5vcen4hf38v3ldspao5q2upjqj7s442xxri3vq6q2hhgn'; 

  @override
  void initState() {
    super.initState();
    _loadWordOfTheDay();
  }

  Future<void> _loadWordOfTheDay() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T').first;
    final cacheKey = 'word_${selectedLevel}_$today';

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

    final filters = levelFilterMap[selectedLevel]!;
    final uri = Uri.https(
      'api.wordnik.com',
      '/v4/words.json/randomWord',
      {
        'api_key': apiKey,
        'hasDictionaryDef': 'true',
        'minCorpusCount': filters['minCorpusCount'].toString(),
        if (filters.containsKey('minLength')) 'minLength': filters['minLength'].toString(),
        if (filters.containsKey('maxLength')) 'maxLength': filters['maxLength'].toString(),
      },
    );

    final wordResponse = await http.get(uri);

    if (wordResponse.statusCode == 200) {
      final wordData = jsonDecode(wordResponse.body);
      final fetchedWord = wordData['word'];

      final definitionResponse = await http.get(Uri.https(
        'api.wordnik.com',
        '/v4/word.json/$fetchedWord/definitions',
        {
          'limit': '1',
          'api_key': apiKey,
        },
      ));

      final exampleResponse = await http.get(Uri.https(
        'api.wordnik.com',
        '/v4/word.json/$fetchedWord/topExample',
        {
          'api_key': apiKey,
        },
      ));

      setState(() {
        word = fetchedWord;
        definition = (definitionResponse.statusCode == 200 && jsonDecode(definitionResponse.body).isNotEmpty)
            ? jsonDecode(definitionResponse.body)[0]['text']
            : 'No definition available.';
        example = (exampleResponse.statusCode == 200)
            ? jsonDecode(exampleResponse.body)['text']
            : 'No example available.';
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
        definition = 'Could not fetch data.';
        example = '';
        isLoading = false;
      });
    }
  }

  void _changeLevel(String? newLevel) {
    if (newLevel == null) return;
    setState(() => selectedLevel = newLevel);
    _loadWordOfTheDay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Word of the Day'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButton<String>(
                    value: selectedLevel,
                    items: levelFilterMap.keys.map((level) {
                      return DropdownMenuItem(value: level, child: Text(level));
                    }).toList(),
                    onChanged: _changeLevel,
                  ),
                  const SizedBox(height: 24),
                  Text('📘 Word: $word', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Text('📖 Definition:\n$definition', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 16),
                  Text('📝 Example:\n$example', style: const TextStyle(fontSize: 18)),
                ],
              ),
      ),
    );
  }
}
