import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  static const String _baseUrl = 'https://translate.googleapis.com/translate_a/single';

  Future<String> translate(String text, {String from = 'en', String to = 'id'}) async {
    if (text.isEmpty) return text;
    try {
      final uri = Uri.parse(_baseUrl).replace(queryParameters: {
        'client': 'gtx',
        'sl': from,
        'tl': to,
        'dt': 't',
        'q': text,
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return text;

      final decoded = json.decode(utf8.decode(response.bodyBytes));
      final segments = decoded[0] as List<dynamic>;
      final translated = segments.map((segment) => segment[0] as String).join();
      return translated.isNotEmpty ? translated : text;
    } catch (_) {
      return text;
    }
  }
}
