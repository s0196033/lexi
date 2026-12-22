
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_deck.dart';
import '../models/saved_deck_word.dart';

class UserDeckService {
  static const String _decksKey = 'user_decks';
  static const String _wordsKey = 'user_deck_words';

  // Загрузить пользовательские колоды
  Future<List<UserDeck>> loadDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_decksKey);

    if (savedData == null) return [];

    final decoded = jsonDecode(savedData) as List;

    return decoded
        .map((item) => UserDeck.fromMap(
      Map<String, dynamic>.from(item),
    ))
        .toList();
  }

  // Сохранить список колод
  Future<void> saveDecks(List<UserDeck> decks) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      decks.map((deck) => deck.toMap()).toList(),
    );

    await prefs.setString(_decksKey, encoded);
  }

  // Создать новую колоду
  Future<UserDeck> createDeck({
    required String name,
    required String description,
  }) async {
    final decks = await loadDecks();

    final deck = UserDeck(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
    );

    decks.add(deck);
    await saveDecks(decks);

    return deck;
  }

  // Изменить название или описание колоды
  Future<void> updateDeck(UserDeck updatedDeck) async {
    final decks = await loadDecks();

    final index = decks.indexWhere(
          (deck) => deck.id == updatedDeck.id,
    );

    if (index == -1) return;

    decks[index] = updatedDeck;
    await saveDecks(decks);
  }

  // Удалить колоду и все слова, находящиеся в ней
  Future<void> deleteDeck(String deckId) async {
    final decks = await loadDecks();

    decks.removeWhere((deck) => deck.id == deckId);
    await saveDecks(decks);

    final words = await loadWords();

    words.removeWhere((word) => word.deckId == deckId);
    await saveWords(words);
  }

  // Загрузить все сохранённые слова
  Future<List<SavedDeckWord>> loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_wordsKey);

    if (savedData == null) return [];

    final decoded = jsonDecode(savedData) as List;

    return decoded
        .map((item) => SavedDeckWord.fromMap(
      Map<String, dynamic>.from(item),
    ))
        .toList();
  }

  // Сохранить список слов
  Future<void> saveWords(List<SavedDeckWord> words) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      words.map((word) => word.toMap()).toList(),
    );

    await prefs.setString(_wordsKey, encoded);
  }

  // Добавить слово в выбранную колоду
  Future<bool> addWordToDeck({
    required String deckId,
    required String english,
    required String transcription,
    required String translation,
    required String example,
    required String exampleTranslation,
  }) async {
    final words = await loadWords();

    final alreadyExists = words.any(
          (word) =>
      word.deckId == deckId &&
          word.english.toLowerCase() == english.trim().toLowerCase(),
    );

    if (alreadyExists) return false;

    words.add(
      SavedDeckWord(
        deckId: deckId,
        english: english.trim(),
        transcription: transcription.trim(),
        translation: translation.trim(),
        example: example.trim(),
        exampleTranslation: exampleTranslation.trim(),
      ),
    );

    await saveWords(words);
    return true;
  }

  // Получить слова конкретной колоды
  Future<List<SavedDeckWord>> loadWordsForDeck(
      String deckId,
      ) async {
    final words = await loadWords();

    return words
        .where((word) => word.deckId == deckId)
        .toList();
  }

  // Удалить слово из выбранной колоды
  Future<void> removeWordFromDeck({
    required String deckId,
    required String english,
  }) async {
    final words = await loadWords();

    words.removeWhere(
          (word) =>
      word.deckId == deckId &&
          word.english.toLowerCase() == english.toLowerCase(),
    );

    await saveWords(words);
  }
}
