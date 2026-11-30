import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word_progress.dart';
import 'package:flutter/foundation.dart';

class ProgressService {
  static const String _storageKey = 'word_progress';

  // Сохраняем прогресс всех слов
  Future<void> saveProgress(List<WordProgress> progressList) async {
    final prefs = await SharedPreferences.getInstance();

    final progressJson = progressList
        .map((progress) => progress.toMap())
        .toList();

    final encodedData = jsonEncode(progressJson);

    await prefs.setString(_storageKey, encodedData);
  }

  // Загружаем сохранённый прогресс
  Future<List<WordProgress>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      return [];
    }

    final decodedData = jsonDecode(savedData) as List;

    return decodedData
        .map((item) => WordProgress.fromMap(item))
        .toList();
  }
}