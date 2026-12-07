
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/dictionary_entry.dart';

class DictionaryApiService {
  static Future<DictionaryEntry> lookupWord(String word) async {
    final cleanedWord = word.trim();

    if (cleanedWord.isEmpty) {
      throw Exception('Введите английское слово.');
    }

    final url = Uri.parse(SupabaseConfig.dictionaryFunctionUrl);

    try {
      final response = await http
          .post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'apikey': SupabaseConfig.publishableKey,
        },
        body: jsonEncode({
          'word': cleanedWord,
        }),
      )
          .timeout(const Duration(seconds: 30));

      // Преобразуем ответ сервера в JSON.
      final responseData = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (response.statusCode != 200) {
        String errorMessage = 'Не удалось найти слово.';

        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['error']?.toString() ??
              responseData['message']?.toString() ??
              errorMessage;
        }

        throw Exception(
          'Ошибка ${response.statusCode}: $errorMessage',
        );
      }

      if (responseData is! Map<String, dynamic>) {
        throw Exception('Сервер вернул данные в неожиданном формате.');
      }

      if (responseData['data'] == null) {
        throw Exception('Информация о слове не найдена.');
      }

      return DictionaryEntry.fromJson(responseData);
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception('Ошибка соединения: $e');
    }
  }
}
