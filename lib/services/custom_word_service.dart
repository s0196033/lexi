
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import '../models/custom_word.dart';

class CustomWordService {
  static const String _storageKey = 'custom_dictionary_words';

  // Загрузить пользовательские слова.
  Future<List<CustomWord>> loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(data);

      return decoded
          .map(
            (item) => CustomWord.fromMap(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Сохранить пользовательские слова.
  Future<void> saveWords(List<CustomWord> words) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode(
      words.map((word) => word.toMap()).toList(),
    );

    await prefs.setString(_storageKey, data);
  }

  // Сохранить фотографию в папке приложения.
  Future<String> saveImage(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();

    final imagesDirectory = Directory(
      '${directory.path}/custom_word_images',
    );

    if (!await imagesDirectory.exists()) {
      await imagesDirectory.create(recursive: true);
    }

    final extension = sourcePath.contains('.')
        ? sourcePath.substring(sourcePath.lastIndexOf('.'))
        : '.jpg';

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}$extension';

    final destinationPath =
        '${imagesDirectory.path}/$fileName';

    final copiedFile = await File(sourcePath).copy(destinationPath);

    return copiedFile.path;
  }

  // Удалить фотографию.
  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      return;
    }

    try {
      final file = File(imagePath);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ошибка удаления фотографии не должна мешать работе приложения.
    }
  }

  // Добавить новое слово.
  Future<bool> addWord(CustomWord word) async {
    final words = await loadWords();

    final alreadyExists = words.any(
          (item) =>
      item.english.toLowerCase() ==
          word.english.toLowerCase(),
    );

    if (alreadyExists) {
      return false;
    }

    words.add(word);
    await saveWords(words);

    return true;
  }

  // Обновить существующее слово.
  Future<void> updateWord(CustomWord updatedWord) async {
    final words = await loadWords();

    final index = words.indexWhere(
          (word) => word.id == updatedWord.id,
    );

    if (index == -1) return;

    words[index] = updatedWord;
    await saveWords(words);
  }

  // Удалить слово из словаря.
  Future<void> removeWord(String id) async {
    final words = await loadWords();

    final index = words.indexWhere(
          (word) => word.id == id,
    );

    if (index == -1) return;

    final word = words[index];

    words.removeAt(index);

    await saveWords(words);

    await deleteImage(word.imagePath);
  }
}
