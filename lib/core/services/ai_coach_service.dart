import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_secrets.dart';

/// Calls the Anthropic Messages API to give a child-friendly pronunciation
/// coaching response based on what the student said vs the target passage.
class AiCoachService {
  static const _endpoint = 'https://api.anthropic.com/v1/messages';

  // claude-haiku is fast (~1 s), cheap, and more than capable for this task.
  static const _model = 'claude-haiku-4-5-20251001';

  static Future<String> getPronunciationFeedback({
    required String targetPassage,
    required String spokenText,
    required int matchedWords,
    required int totalWords,
  }) async {
    final key = AppSecrets.anthropicApiKey;
    if (key.isEmpty) {
      return '⚙️ AI coach is not set up yet.\n'
          'Ask your teacher to add the API key so you can get personalised tips!';
    }

    final accuracy =
        totalWords == 0 ? 0 : ((matchedWords / totalWords) * 100).round();

    final userMessage = '''
You are a warm, encouraging reading coach for children aged 6–12 learning English.

Target sentence: "$targetPassage"
What the child said: "${spokenText.trim().isEmpty ? "(nothing was detected)" : spokenText.trim()}"
Words matched: $matchedWords out of $totalWords ($accuracy%)

Give exactly 2–3 short sentences of feedback:
• Start with one genuine compliment (even if accuracy is low).
• Mention 1–2 specific words that were tricky or missing, using the child's first-person voice ("You said … instead of …").
• End with one simple, concrete tip they can use right now.

Rules: Use very simple words. Be warm, never harsh. No bullet points — write in plain sentences.
''';

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'x-api-key': key,
              'anthropic-version': '2023-06-01',
              'content-type': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'max_tokens': 180,
              'messages': [
                {'role': 'user', 'content': userMessage},
              ],
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final text = (data['content'] as List).first['text'] as String;
        return text.trim();
      } else {
        debugPrint('AiCoachService: ${response.statusCode} ${response.body}');
        return '🌐 Couldn\'t reach the AI coach right now. Try again in a moment!';
      }
    } catch (e) {
      debugPrint('AiCoachService error: $e');
      return '🌐 Couldn\'t reach the AI coach right now. Check your connection and try again!';
    }
  }
}
