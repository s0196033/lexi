
class DictionaryEntry {
  final String word;
  final String pronunciation;
  final String cefrLevel;
  final List<String> translations;
  final List<DictionaryDefinition> definitions;
  final List<String> examples;
  final String attribution;
  final String attributionUrl;

  DictionaryEntry({
    required this.word,
    required this.pronunciation,
    required this.cefrLevel,
    required this.translations,
    required this.definitions,
    required this.examples,
    required this.attribution,
    required this.attributionUrl,
  });

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final data = _asMap(json['data']);
    final meta = _asMap(json['meta']);

    // Получаем русский перевод.
    final translations = <String>[];
    final translationGroups = data['translations'];

    if (translationGroups is List) {
      for (final group in translationGroups) {
        final groupMap = _asMap(group);

        if (groupMap['code'] == 'ru') {
          final words = groupMap['words'];

          if (words is List) {
            for (final item in words) {
              final wordMap = _asMap(item);
              final translation = _asString(wordMap['word']);

              if (translation.isNotEmpty &&
                  !translations.contains(translation)) {
                translations.add(translation);
              }
            }
          }
        }
      }
    }

    // Получаем определения слова.
    final definitions = <DictionaryDefinition>[];
    final definitionItems = data['definitions'];

    if (definitionItems is List) {
      for (final item in definitionItems) {
        final definitionMap = _asMap(item);

        definitions.add(
          DictionaryDefinition(
            partOfSpeech: _asString(definitionMap['pos']),
            meaning: _asString(definitionMap['sense']),
            register: _asString(definitionMap['register']),
          ),
        );
      }
    }

    // Получаем примеры употребления.
    final examples = <String>[];
    final exampleGroups = data['examples'];

    if (exampleGroups is List) {
      for (final group in exampleGroups) {
        final groupMap = _asMap(group);
        final items = groupMap['examples'];

        if (items is List) {
          for (final item in items) {
            String example = '';

            if (item is String) {
              example = item;
            } else {
              final exampleMap = _asMap(item);

              example = _asString(
                exampleMap['text'] ??
                    exampleMap['sentence'] ??
                    exampleMap['example'],
              );
            }

            if (example.isNotEmpty && !examples.contains(example)) {
              examples.add(example);
            }
          }
        }
      }
    }

    // Получаем информацию об источнике данных.
    final attributionData = _asMap(meta['attribution']);

    return DictionaryEntry(
      word: _asString(data['word']),
      pronunciation: _asString(data['pronunciation_ipa']),
      cefrLevel: _asString(data['cefr_level']).toUpperCase(),
      translations: translations,
      definitions: definitions,
      examples: examples,
      attribution: _asString(attributionData['text']),
      attributionUrl: _asString(attributionData['url']),
    );
  }
}

class DictionaryDefinition {
  final String partOfSpeech;
  final String meaning;
  final String register;

  DictionaryDefinition({
    required this.partOfSpeech,
    required this.meaning,
    required this.register,
  });
}

// Вспомогательные функции для безопасного чтения JSON.
Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  return {};
}

String _asString(dynamic value) {
  if (value == null) {
    return '';
  }

  return value.toString();
}
