import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/learning_event.dart';

class LearningHistoryService {
  static const String storageKey = 'learning_history';

  // Сохраняем новое событие обучения
  Future<void> saveEvent(LearningEvent event) async {
    final prefs = await SharedPreferences.getInstance();

    // Загружаем уже сохранённую историю
    final savedData = prefs.getString(storageKey);

    List<LearningEvent> events = [];

    if (savedData != null) {
      final decodedData = jsonDecode(savedData) as List;

      events = decodedData.map((item) {
        return LearningEvent.fromMap(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    // Добавляем новое событие
    events.add(event);

    // Сохраняем обновлённую историю
    final encodedData = jsonEncode(
      events.map((event) => event.toMap()).toList(),
    );

    await prefs.setString(storageKey, encodedData);
  }

  // Загружаем всю историю обучения
  Future<List<LearningEvent>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(storageKey);

    if (savedData == null) {
      return [];
    }

    final decodedData = jsonDecode(savedData) as List;

    return decodedData.map((item) {
      return LearningEvent.fromMap(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}