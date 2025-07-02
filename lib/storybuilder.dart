// Flutter Story Builder Page with CEFR + Voice Input + Whisper Integration
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:convert';

class StoryBuilderPage extends StatefulWidget {
  const StoryBuilderPage({super.key});

  @override
  _StoryBuilderPageState createState() => _StoryBuilderPageState();
}

class _StoryBuilderPageState extends State<StoryBuilderPage> {
  String character = '';
  String setting = '';
  String plotType = '';
  String cefrLevel = '';
  String storyText = '';
  String comicPreview = '';
  String narrationText = '';
  bool isLoading = false;
  late stt.SpeechToText _speech;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> generateStory() async {
    setState(() => isLoading = true);
    final response = await http.post(
      Uri.parse('http://localhost:3000/api/generate-story'),
      headers: { 'Content-Type': 'application/json' },
      body: jsonEncode({
        'character': character,
        'setting': setting,
        'plotType': plotType,
        'cefrLevel': cefrLevel,
      }),
    );
    if (response.statusCode == 200) {
      setState(() {
        storyText = jsonDecode(response.body)['story'];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      print('Error: ${response.body}');
    }
  }

  Future<void> generateComic() async {
    setState(() => isLoading = true);
    // Placeholder call to generate comic
    await Future.delayed(Duration(seconds: 1));
    setState(() {
      comicPreview = 'Comic strip based on story...';
      isLoading = false;
    });
  }

  Future<void> startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      _speech.listen(onResult: (val) {
        setState(() {
          narrationText = val.recognizedWords;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('📖 Story Builder')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose Your Story Ingredients', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                hint: Text('Character'),
                value: character.isEmpty ? null : character,
                items: ['Wizard', 'Robot', 'Dragon'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => character = val!),
              ),
              DropdownButton<String>(
                hint: Text('Setting'),
                value: setting.isEmpty ? null : setting,
                items: ['Forest', 'Space', 'Castle'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => setting = val!),
              ),
              DropdownButton<String>(
                hint: Text('Plot Type'),
                value: plotType.isEmpty ? null : plotType,
                items: ['Adventure', 'Friendship', 'Mystery'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => plotType = val!),
              ),
              DropdownButton<String>(
                hint: Text('CEFR Level'),
                value: cefrLevel.isEmpty ? null : cefrLevel,
                items: ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'].map((e) => DropdownMenuItem(value: e, child: Text('Level $e'))).toList(),
                onChanged: (val) => setState(() => cefrLevel = val!),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : generateStory,
                child: Text(isLoading ? 'Generating Story...' : 'Generate Story'),
              ),
              SizedBox(height: 20),
              TextField(
                controller: TextEditingController(text: storyText),
                maxLines: 10,
                onChanged: (val) => storyText = val,
                decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'Your story here...'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading || storyText.isEmpty ? null : generateComic,
                child: Text(isLoading ? 'Generating Comic...' : 'Generate Comic Strip (Optional)'),
              ),
              if (comicPreview.isNotEmpty) ...[
                SizedBox(height: 20),
                Text('🖼️ Comic Strip Preview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: EdgeInsets.all(12),
                  color: Colors.grey[200],
                  child: Text(comicPreview),
                ),
              ],
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: startListening,
                child: Text('🎤 Start Narrating'),
              ),
              if (narrationText.isNotEmpty) ...[
                SizedBox(height: 10),
                Text('🗣️ You said:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(narrationText),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
