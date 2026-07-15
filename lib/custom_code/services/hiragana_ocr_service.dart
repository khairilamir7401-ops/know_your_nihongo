import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class HiraganaOcrService {
  static final String _apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
  static final String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<OcrResult> evaluateDrawing({
    required Uint8List? imageBytes,
    required String expectedCharacter,
  }) async {
    if (_apiKey.isEmpty) {
      return OcrResult(
        success: false,
        recognizedCharacter: '',
        message: 'API key not configured. Please set GROQ_API_KEY in .env file.',
        isCorrect: false,
      );
    }

    if (imageBytes == null) {
      return OcrResult(
        success: false,
        recognizedCharacter: '',
        message: 'Failed to capture drawing. Please try again.',
        isCorrect: false,
      );
    }

    final String base64Image = base64Encode(imageBytes);

    final requestBody = {
      'model': 'meta-llama/llama-4-scout-17b-16e-instruct',
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text':
                  'Look at this image. A user has drawn a Japanese hiragana character on a white canvas. '
                      'Identify the single hiragana character they drew. '
                      'Respond with ONLY the single hiragana character, nothing else. '
                      'If you cannot identify any character, respond with a single question mark.',
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:image/png;base64,$base64Image',
              },
            },
          ],
        },
      ],
      'max_tokens': 10,
      'temperature': 0.1,
    };

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final String recognized =
            responseData['choices'][0]['message']['content'].trim();

        final bool isCorrect = recognized == expectedCharacter;

        return OcrResult(
          success: true,
          recognizedCharacter: recognized,
          expectedCharacter: expectedCharacter,
          isCorrect: isCorrect,
          message: isCorrect
              ? 'Correct! You wrote "$expectedCharacter" properly.'
              : 'Expected "$expectedCharacter" but we recognized "$recognized". Try again!',
        );
      } else {
        return OcrResult(
          success: false,
          recognizedCharacter: '',
          message: 'API error (${response.statusCode}): ${response.body}',
          isCorrect: false,
        );
      }
    } catch (e) {
      return OcrResult(
        success: false,
        recognizedCharacter: '',
        message: 'Network error: $e',
        isCorrect: false,
      );
    }
  }
}

class OcrResult {
  final bool success;
  final String recognizedCharacter;
  final String expectedCharacter;
  final bool isCorrect;
  final String message;

  OcrResult({
    required this.success,
    required this.recognizedCharacter,
    this.expectedCharacter = '',
    required this.isCorrect,
    required this.message,
  });
}
