import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../config/app_secrets.dart';

/// Transcribes an audio file using the OpenAI Whisper API.
///
/// The [prompt] parameter (optional) should be the target sentence the child
/// was supposed to read — Whisper uses it as prior context, significantly
/// improving accuracy for known vocabulary.
class WhisperService {
  static const _endpoint = 'https://api.openai.com/v1/audio/transcriptions';
  static const _model    = 'whisper-1';

  static Future<String> transcribe(
    String filePath, {
    String? prompt,
    String language = 'en',
  }) async {
    final key = AppSecrets.openAiApiKey;
    if (key.isEmpty) {
      throw const WhisperException('OpenAI key not configured. '
          'Run with --dart-define=OPENAI_KEY=sk-...');
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      throw WhisperException('Recording file not found: $filePath');
    }

    final request = http.MultipartRequest('POST', Uri.parse(_endpoint))
      ..headers['Authorization'] = 'Bearer $key'
      ..fields['model']    = _model
      ..fields['language'] = language
      ..fields['response_format'] = 'json';

    // Passing the target sentence as a prompt lets Whisper favour the words
    // it knows the child should be saying — a free accuracy boost.
    if (prompt != null && prompt.isNotEmpty) {
      request.fields['prompt'] = prompt;
    }

    request.files.add(await http.MultipartFile.fromPath(
      'file',
      filePath,
      filename: 'recording.aac',
      contentType: MediaType('audio', 'aac'),
    ));

    try {
      final streamed  = await request.send().timeout(const Duration(seconds: 30));
      final response  = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return (data['text'] as String? ?? '').trim();
      } else {
        debugPrint('WhisperService: ${response.statusCode} ${response.body}');
        throw WhisperException(
          'Whisper returned ${response.statusCode}. Check your API key and quota.',
        );
      }
    } on WhisperException {
      rethrow;
    } catch (e) {
      throw WhisperException('Transcription failed: $e');
    }
  }
}

class WhisperException implements Exception {
  const WhisperException(this.message);
  final String message;
  @override
  String toString() => 'WhisperException: $message';
}
