
class SavedDeckWord {
  final String deckId;
  final String english;
  final String transcription;
  final String translation;
  final String example;
  final String exampleTranslation;

  const SavedDeckWord({
    required this.deckId,
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
  });

  Map<String, dynamic> toMap() {
    return {
      'deckId': deckId,
      'english': english,
      'transcription': transcription,
      'translation': translation,
      'example': example,
      'exampleTranslation': exampleTranslation,
    };
  }

  factory SavedDeckWord.fromMap(Map<String, dynamic> map) {
    return SavedDeckWord(
      deckId: map['deckId'] ?? '',
      english: map['english'] ?? '',
      transcription: map['transcription'] ?? '',
      translation: map['translation'] ?? '',
      example: map['example'] ?? '',
      exampleTranslation: map['exampleTranslation'] ?? '',
    );
  }
}
