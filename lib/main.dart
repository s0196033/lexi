
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/word_progress.dart';
import 'services/progress_service.dart';
import 'screens/statistics_screen.dart';
import 'screens/profile_screen.dart';
import 'models/learning_event.dart';
import 'services/learning_history_service.dart';
import 'models/dictionary_entry.dart';
import 'services/dictionary_api_service.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'models/user_deck.dart';
import 'models/saved_deck_word.dart';
import 'services/user_deck_service.dart';

void main() {
  runApp(const LexiCardsApp());
}

class LexiCardsApp extends StatelessWidget {
  const LexiCardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LexiCards',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF9F2),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE99A56),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  List<Word>? selectedStudyWords;
  bool showTranslation = false;

  final List<String> titles = [
    'Словарь',
    'Колоды',
    'Карточки',
    'Статистика',
    'Профиль',
  ];

  final List<IconData> icons = [
    Icons.menu_book_rounded,
    Icons.layers_rounded,
    Icons.style_rounded,
    Icons.bar_chart_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LexiCards',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),
        backgroundColor: const Color(0xFFFFF9F2),
      ),


      body: selectedIndex == 0
          ? const DictionaryScreen()
          : selectedIndex == 1
          ? DecksScreen(
              onStartStudy: (studyWords) {
                setState(() {
                  selectedStudyWords = studyWords;
                  selectedIndex = 2;
                });
              },
            )
          : selectedIndex == 2
          ? StudyScreen(
              studyWords: selectedStudyWords ?? words,
            )
          : selectedIndex == 3
          ? const StatisticsScreen()
          : selectedIndex == 4
          ? const ProfileScreen()
          : Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icons[selectedIndex],
              size: 64,
              color: const Color(0xFFE99A56),
            ),
            const SizedBox(height: 16),
            Text(
              titles[selectedIndex],
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF694832),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Добро пожаловать в LexiCards!',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF806D5D),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: [
          for (int i = 0; i < titles.length; i++)
            NavigationDestination(
              icon: Icon(icons[i]),
              label: titles[i],
            ),
        ],
      ),
    );
  }
}

class Word {
  final String english;
  final String transcription;
  final String translation;
  final String example;
  final String exampleTranslation;

  const Word({
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
  });
}

const List<Word> words = [
  Word(
    english: 'beautiful',
    transcription: '/ˈbjuːtɪfəl/',
    translation: 'красивый, прекрасный',
    example: 'She has a beautiful smile.',
    exampleTranslation: 'У неё красивая улыбка.',
  ),
  Word(
    english: 'brave',
    transcription: '/breɪv/',
    translation: 'смелый, храбрый',
    example: 'He is a brave person.',
    exampleTranslation: 'Он смелый человек.',
  ),
  Word(
    english: 'deep',
    transcription: '/diːp/',
    translation: 'глубокий',
    example: 'He has deep feelings.',
    exampleTranslation: 'У него глубокие чувства.',
  ),
  Word(
    english: 'love',
    transcription: '/lʌv/',
    translation: 'любовь; любить',
    example: 'Love makes us stronger.',
    exampleTranslation: 'Любовь делает нас сильнее.',
  ),
  Word(
    english: 'travel',
    transcription: '/ˈtrævəl/',
    translation: 'путешествовать; путешествие',
    example: 'I love to travel.',
    exampleTranslation: 'Я люблю путешествовать.',
  ),
  Word(
    english: 'airport',
    transcription: '/ˈeəpɔːt/',
    translation: 'аэропорт',
    example: 'We arrived at the airport early.',
    exampleTranslation: 'Мы приехали в аэропорт рано.',
  ),
  Word(
    english: 'ticket',
    transcription: '/ˈtɪkɪt/',
    translation: 'билет',
    example: 'I bought a plane ticket.',
    exampleTranslation: 'Я купила билет на самолёт.',
  ),
  Word(
    english: 'business',
    transcription: '/ˈbɪznəs/',
    translation: 'бизнес; дело',
    example: 'She works in business.',
    exampleTranslation: 'Она работает в бизнесе.',
  ),
  Word(
    english: 'computer',
    transcription: '/kəmˈpjuːtə/',
    translation: 'компьютер',
    example: 'My computer is new.',
    exampleTranslation: 'Мой компьютер новый.',
  ),
  Word(
    english: 'project',
    transcription: '/ˈprɒdʒekt/',
    translation: 'проект',
    example: 'We started a new project.',
    exampleTranslation: 'Мы начали новый проект.',
  ),
  Word(
    english: 'give up',
    transcription: '/ɡɪv ʌp/',
    translation: 'сдаваться; бросать',
    example: 'Never give up.',
    exampleTranslation: 'Никогда не сдавайся.',
  ),
  Word(
    english: 'find out',
    transcription: '/faɪnd aʊt/',
    translation: 'выяснять; узнавать',
    example: 'I want to find out the truth.',
    exampleTranslation: 'Я хочу узнать правду.',
  ),
  Word(
    english: 'carry on',
    transcription: '/ˈkæri ɒn/',
    translation: 'продолжать',
    example: 'Please carry on working.',
    exampleTranslation: 'Пожалуйста, продолжай работать.',
  ),
];


class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String searchQuery = '';

  // Данные, полученные из FreeDict
  DictionaryEntry? onlineEntry;

  // Состояние загрузки
  bool isOnlineLoading = false;

  // Сообщение об ошибке
  String? onlineError;

  final TextEditingController searchController =
  TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Поиск по английскому слову и русскому переводу
  List<Word> get foundWords {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return words;
    }

    return words.where((word) {
      return word.english.toLowerCase().contains(query) ||
          word.translation.toLowerCase().contains(query);
    }).toList();
  }

  // Открытие подробной информации о слове
  void openWordDetails(Word word) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return WordDetailsSheet(word: word);
      },
    );
  }

  // Открытие подробной информации из FreeDict
  void openOnlineWordDetails(DictionaryEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return OnlineWordDetailsSheet(entry: entry);
      },
    );
  }

  // Поиск слова через FreeDict
  Future<void> searchOnline() async {
    final query = searchQuery.trim();

    if (query.isEmpty) return;

    setState(() {
      isOnlineLoading = true;
      onlineEntry = null;
      onlineError = null;
    });

    try {
      final result = await DictionaryApiService.lookupWord(query);

      if (!mounted) return;

      setState(() {
        onlineEntry = result;
        isOnlineLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        onlineError = e.toString().replaceFirst('Exception: ', '');
        isOnlineLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = foundWords;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Английский словарь',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF694832),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Находите новые слова и изучайте их значение',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF806D5D),
            ),
          ),

          const SizedBox(height: 20),

          // Поле поиска
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Английское слово или перевод...',
              hintStyle: const TextStyle(
                color: Color(0xFFB5A69A),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFFE99A56),
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  searchController.clear();
                  setState(() {
                    searchQuery = '';
                  });
                },
              )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFE99A56),
                  width: 1.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Кнопка поиска через FreeDict
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: searchQuery.trim().isEmpty || isOnlineLoading
                  ? null
                  : searchOnline,
              icon: isOnlineLoading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Icon(Icons.language_rounded),
              label: Text(
                isOnlineLoading
                    ? 'Ищем слово...'
                    : 'Найти в онлайн-словаре',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE99A56),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFD8C5B3),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Сообщение об ошибке онлайн-поиска
          if (onlineError != null) ...[
            const SizedBox(height: 10),
            Text(
              onlineError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
              ),
            ),
          ],

          // Результат онлайн-поиска
          if (onlineEntry != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  openOnlineWordDetails(onlineEntry!);
                },
                child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      onlineEntry!.word,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF694832),
                      ),
                    ),
                    if (onlineEntry!.pronunciation.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          onlineEntry!.pronunciation,
                          style: const TextStyle(
                            color: Color(0xFF806D5D),
                          ),
                        ),
                      ),
                    if (onlineEntry!.cefrLevel.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Уровень: ${onlineEntry!.cefrLevel}',
                          style: const TextStyle(
                            color: Color(0xFFE99A56),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    const Text(
                      'Перевод',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF694832),
                      ),
                    ),
                    Text(
                      onlineEntry!.translations.isEmpty
                          ? 'Перевод не найден'
                          : onlineEntry!.translations.join(', '),
                      style: const TextStyle(
                        color: Color(0xFF806D5D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (onlineEntry!.attribution.isNotEmpty)
                      Text(
                        onlineEntry!.attribution,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF806D5D),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          ],

          const SizedBox(height: 20),

          // Количество найденных слов
          Text(
            searchQuery.isEmpty
                ? 'Доступные слова (${results.length})'
                : 'Результаты поиска (${results.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF694832),
            ),
          ),

          const SizedBox(height: 12),

          // Результаты поиска
          Expanded(
            child: results.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 60,
                    color: Color(0xFFD8C5B3),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Слово не найдено',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF694832),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Попробуйте изменить поисковый запрос',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF806D5D),
                    ),
                  ),
                ],
              ),
            )
                : ListView.separated(
              itemCount: results.length,
              separatorBuilder: (context, index) {
                return const SizedBox(height: 8);
              },
              itemBuilder: (context, index) {
                final word = results[index];

                return Card(
                  color: Colors.white,
                  elevation: 1,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      word.english,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF694832),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            word.transcription,
                            style: const TextStyle(
                              color: Color(0xFF806D5D),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            word.translation,
                            style: const TextStyle(
                              color: Color(0xFF694832),
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFE99A56),
                    ),
                    onTap: () {
                      openWordDetails(word);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Подробная информация о слове из FreeDict
class OnlineWordDetailsSheet extends StatelessWidget {
  final DictionaryEntry entry;

  final FlutterTts flutterTts = FlutterTts();

  Future<void> speakWord(String word) async {
    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(word);
  }

  OnlineWordDetailsSheet({
    super.key,
    required this.entry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFF9F2),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C5B3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Center(
                child: Text(
                  entry.word,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
              ),

              if (entry.pronunciation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        entry.pronunciation,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF806D5D),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          speakWord(entry.word);
                        },
                        icon: const Icon(
                          Icons.volume_up_rounded,
                          color: Color(0xFFE99A56),
                        ),
                        tooltip: 'Прослушать произношение',
                      ),
                    ],
                  ),
                  ),
              ],

              if (entry.cefrLevel.isNotEmpty) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Уровень CEFR: ${entry.cefrLevel}',
                    style: const TextStyle(
                      color: Color(0xFFE99A56),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 28),

              const Text(
                'Перевод',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),

              _buildSection(
                entry.translations.isEmpty
                    ? 'Перевод не найден'
                    : entry.translations.join(', '),
              ),

              const SizedBox(height: 24),

              const Text(
                'Значения слова',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),

              if (entry.definitions.isEmpty)
                _buildSection('Значения не найдены')
              else
                ...entry.definitions.map(
                      (definition) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildSection(
                      [
                        if (definition.partOfSpeech.isNotEmpty)
                          definition.partOfSpeech,
                        definition.meaning,
                        if (definition.register.isNotEmpty)
                          '(${definition.register})',
                      ].join(' — '),
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              const Text(
                'Примеры употребления',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),

              if (entry.examples.isEmpty)
                _buildSection('Примеры не найдены')
              else
                ...entry.examples.map(
                      (example) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildSection(example),
                  ),
                ),

              const SizedBox(height: 20),

              if (entry.attribution.isNotEmpty)
                Center(
                  child: Text(
                    entry.attribution,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF806D5D),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE99A56),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Закрыть'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFF694832),
        ),
      ),
    );
  }
}

// Экран с подробной информацией о слове
class WordDetailsSheet extends StatelessWidget {
  final Word word;
  final FlutterTts flutterTts = FlutterTts();

  Future<void> speakWord(String word) async {
    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(word);
  }

  WordDetailsSheet({
    super.key,
    required this.word,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFF9F2),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Полоска в верхней части окна
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C5B3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Английское слово
              Center(
                child: Text(
                  word.english,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Транскрипция
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      word.transcription,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF806D5D),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        speakWord(word.english);
                      },
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: Color(0xFFE99A56),
                      ),
                      tooltip: 'Прослушать произношение',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Перевод
              const Text(
                'Перевод',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  word.translation,
                  style: const TextStyle(
                    fontSize: 19,
                    color: Color(0xFFE99A56),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Пример употребления
              const Text(
                'Пример употребления',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.example,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF694832),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      word.exampleTranslation,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF806D5D),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Кнопка закрытия
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE99A56),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Закрыть',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class StudyScreen extends StatefulWidget {
  final List<Word> studyWords;

  const StudyScreen({
    super.key,
    this.studyWords = words,
  });

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final ProgressService progressService = ProgressService();
  // Озвучивание английских слов
  final FlutterTts flutterTts = FlutterTts();

  Future<void> speakWord(String word) async {
    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(word);
  }
  final LearningHistoryService historyService =
  LearningHistoryService();
  List<WordProgress> savedProgress = [];
  List<Word> availableStudyWords = [];
  bool isLoadingProgress = true;

  Future<void> saveWordResult(Word word, bool isKnown) async {
    final progressList = await progressService.loadProgress();

    final existingIndex = progressList.indexWhere(
          (progress) => progress.word == word.english,
    );

    WordProgress progress;

    if (existingIndex != -1) {
      progress = progressList[existingIndex];
    } else {
      progress = WordProgress(word: word.english);
      progressList.add(progress);
    }

    if (isKnown) {
      progress.repetitions++;
      progress.intervalDays = progress.repetitions == 1
          ? 1
          : progress.repetitions == 2
          ? 3
          : progress.intervalDays * 2;
    } else {
      progress.repetitions = 0;
      progress.intervalDays = 0;
    }

    progress.lastReviewed = DateTime.now();
    progress.nextReviewDate = DateTime.now().add(
      Duration(days: progress.intervalDays),
    );

    await progressService.saveProgress(progressList);
    // Сохраняем событие в истории обучения
    await historyService.saveEvent(
      LearningEvent(
        word: word.english,
        isKnown: isKnown,
        reviewedAt: DateTime.now(),
      ),
    );
  }

  int currentCardIndex = 0;
  bool showTranslation = false;
  int knownWords = 0;
  int unknownWords = 0;
  bool isStudyFinished = false;
  List<Word> difficultWords = [];

  @override
  void initState() {
    super.initState();
    loadSavedProgress();
  }

  Future<void> loadSavedProgress() async {
    final progress = await progressService.loadProgress();

    if (!mounted) return;

    setState(() {
      savedProgress = progress;

      availableStudyWords = widget.studyWords
          .where((word) => isWordDue(word))
          .toList();

      isLoadingProgress = false;
    });
  }

  bool isWordDue(Word word) {
    final progressIndex = savedProgress.indexWhere(
          (progress) => progress.word == word.english,
    );

    // Если слово ещё не изучалось — оно доступно для обучения.
    if (progressIndex == -1) {
      return true;
    }

    final progress = savedProgress[progressIndex];

    // Проверяем, наступила ли дата повторения.
    return !progress.nextReviewDate.isAfter(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingProgress) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (availableStudyWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Учебные карточки'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Пока нет слов для повторения. Возвращайтесь позже!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      );
    }
    if (isStudyFinished) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Результаты обучения'),
          backgroundColor: const Color(0xFFFFF9F2),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 80,
                color: Color(0xFFE99A56),
              ),
              const SizedBox(height: 20),
              const Text(
                'Обучение завершено!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              Text('Знаю: $knownWords'),
              Text('Не знаю: $unknownWords'),
              const SizedBox(height: 30),
              if (difficultWords.isNotEmpty) ...[
                const Text(
                  'Слова для повторения:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
                const SizedBox(height: 10),
                ...difficultWords.map(
                      (word) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${word.english} — ${word.translation}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    availableStudyWords = widget.studyWords;

                    currentCardIndex = 0;
                    knownWords = 0;
                    unknownWords = 0;
                    difficultWords.clear();
                    showTranslation = false;
                    isStudyFinished = false;
                  });
                },
                child: const Text('Пройти ещё раз'),
              ),
            ],
          ),
        ),
      );
    }
    final word = availableStudyWords[currentCardIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Учебные карточки',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),
              Text(
                '${currentCardIndex + 1}/${availableStudyWords.length}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF806D5D),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Text(
            'Знаю: $knownWords  •  Не знаю: $unknownWords',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF806D5D),
            ),
          ),

          const SizedBox(height: 24),
          Card(
            color: Colors.white,
            elevation: 3,
            child: SizedBox(
              width: double.infinity,
              height: 280,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      word.english,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF694832),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          word.transcription,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            speakWord(word.english);
                          },
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            color: Color(0xFFE99A56),
                            size: 26,
                          ),
                          tooltip: 'Прослушать произношение',
                        ),
                      ],
                    ),
                    if (showTranslation) ...[
                      const SizedBox(height: 20),
                      Text(
                        word.translation,
                        style: const TextStyle(
                          fontSize: 22,
                          color: Color(0xFFE99A56),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        word.example,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        word.exampleTranslation,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  showTranslation = !showTranslation;
                });
              },
              child: Text(
                showTranslation ? 'Скрыть перевод' : 'Показать перевод',
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (isStudyFinished) return;

                    final currentWord = availableStudyWords[currentCardIndex];

                    await saveWordResult(currentWord, true);

                    if (!mounted) return;

                    setState(() {
                      knownWords++;

                      if (currentCardIndex < availableStudyWords.length - 1) {
                        currentCardIndex++;
                        showTranslation = false;
                      } else {
                        isStudyFinished = true;
                      }
                    });
                  },
                  child: const Text('Знаю'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if (isStudyFinished) return;

                    final currentWord = availableStudyWords[currentCardIndex];

                    await saveWordResult(currentWord, false);

                    if (!mounted) return;

                    setState(() {
                      unknownWords++;
                      difficultWords.add(currentWord);

                      if (currentCardIndex < availableStudyWords.length - 1) {
                        currentCardIndex++;
                        showTranslation = false;
                      } else {
                        isStudyFinished = true;
                      }
                    });
                  },
                  child: const Text('Не знаю'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Deck {
  final String name;
  final String description;
  final int wordCount;
  final IconData icon;
  final List<String> sampleWords;

  const Deck({
    required this.name,
    required this.description,
    required this.wordCount,
    required this.icon,
    required this.sampleWords,
  });
}


const List<Deck> decks = [
  Deck(
    name: 'Travel & Airport',
    description: 'Путешествия и аэропорт',
    wordCount: 64,
    icon: Icons.flight_rounded,
    sampleWords: ['travel', 'airport', 'ticket'],
  ),
  Deck(
    name: 'Business & Tech',
    description: 'Бизнес и IT-лексика',
    wordCount: 120,
    icon: Icons.work_rounded,
    sampleWords: ['business', 'computer', 'project'],
  ),
  Deck(
    name: 'Phrasal Verbs',
    description: 'Фразовые глаголы',
    wordCount: 180,
    icon: Icons.bolt_rounded,
    sampleWords: ['give up', 'find out', 'carry on'],
  ),
  Deck(
    name: 'Oxford 3000',
    description: 'Основная английская лексика',
    wordCount: 95,
    icon: Icons.school_rounded,
    sampleWords: ['beautiful', 'brave', 'love'],
  ),
];


class DecksScreen extends StatelessWidget {
  final void Function(List<Word>) onStartStudy;

  const DecksScreen({
    super.key,
    required this.onStartStudy,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: decks.length,
      itemBuilder: (context, index) {
        final deck = decks[index];


        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFFFE8D0),
              child: Icon(
                deck.icon,
                color: const Color(0xFFE99A56),
              ),
            ),
            title: Text(
              deck.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF694832),
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${deck.description}\n${deck.wordCount} слов',
              ),
            ),
            isThreeLine: true,
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF806D5D),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DeckDetailScreen(
                    deck: deck,
                    onStartStudy: onStartStudy,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class DeckDetailScreen extends StatelessWidget {
  final Deck deck;
  final void Function(List<Word>) onStartStudy;

  const DeckDetailScreen({
    super.key,
    required this.deck,
    required this.onStartStudy,
  });

  @override
  Widget build(BuildContext context) {
    final deckWords = words
        .where((word) => deck.sampleWords.contains(word.english))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(deck.name),
        backgroundColor: const Color(0xFFFFF9F2),
        foregroundColor: const Color(0xFF694832),
      ),
      backgroundColor: const Color(0xFFFFF9F2),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onStartStudy(deckWords);
                },
                child: const Text('Начать обучение'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              deck.description,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF806D5D),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Примеры слов: ${deck.sampleWords.length}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF694832),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: deckWords.length,
                itemBuilder: (context, index) {
                  final word = deckWords[index];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE99A56),
                      ),
                      title: Text(word.english),
                      subtitle: Text(
                        '${word.transcription}\n${word.translation}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}