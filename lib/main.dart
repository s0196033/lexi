
import 'package:flutter/material.dart';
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
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'models/custom_word.dart';
import 'services/custom_word_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'services/notification_service.dart';
import 'screens/auth_screen.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  await NotificationService.initialize();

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
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return const MainScreen();
        }

        return const AuthScreen();
      },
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
  List<Word> allWords = words;
  bool isWordsLoading = true;

  @override
  void initState() {
    super.initState();
    loadAppWords();
  }

  Future<void> loadAppWords() async {
    try {
      final loadedWords = await loadAllBuiltInWords();

      if (!mounted) return;

      setState(() {
        allWords = loadedWords;
        isWordsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      debugPrint('ОШИБКА ЗАГРУЗКИ СЛОВ: $e');

      setState(() {
        isWordsLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки слов: $e')),
      );
    }
  }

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


        body: isWordsLoading
            ? const Center(child: CircularProgressIndicator())
            : selectedIndex == 0
            ? DictionaryScreen(initialWords: allWords)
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
          studyWords: selectedStudyWords ?? allWords,
        )
            : selectedIndex == 3
            ? const StatisticsScreen()
            : const ProfileScreen(),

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
  final String? imagePath;

  const Word({
    required this.english,
    required this.transcription,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
    this.imagePath,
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
Future<List<Word>> loadAllBuiltInWords() async {
  const paths = [
    'assets/decks/travel_airport.json',
    'assets/decks/business_tech.json',
    'assets/decks/phrasal_verbs.json',
    'assets/decks/oxford_3000.json',
  ];

  final result = <Word>[...words];

  for (final path in paths) {
    final jsonString = await rootBundle.loadString(path);
    final List<dynamic> jsonData = jsonDecode(jsonString);
    debugPrint('Загружен файл: $path');
    debugPrint('Количество слов: ${jsonData.length}');

    final loadedWords = jsonData.map((item) {
      return Word(
        english: item['english'],
        transcription: item['transcription'],
        translation: item['translation'],
        example: item['example'],
        exampleTranslation: item['exampleTranslation'],
      );
    }).toList();

    for (final word in loadedWords) {
      final alreadyExists = result.any(
            (existing) =>
        existing.english.toLowerCase() ==
            word.english.toLowerCase(),
      );

      if (!alreadyExists) {
        result.add(word);
      }
    }
  }

  return result;
}

class DictionaryScreen extends StatefulWidget {
  final List<Word> initialWords;

  const DictionaryScreen({
    super.key,
    required this.initialWords,
  });

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String searchQuery = '';

  DictionaryEntry? onlineEntry;
  bool isOnlineLoading = false;
  String? onlineError;

  final TextEditingController searchController =
  TextEditingController();

  final CustomWordService customWordService = CustomWordService();

  List<CustomWord> customWords = [];

  @override
  void initState() {
    super.initState();
    loadCustomWords();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadCustomWords() async {
    final loadedWords = await customWordService.loadWords();

    if (!mounted) return;

    setState(() {
      customWords = loadedWords;
    });
  }

  List<Word> get foundWords {
    final query = searchQuery.trim().toLowerCase();

    final builtInWords = widget.initialWords.where((word) {
      if (query.isEmpty) return true;

      return word.english.toLowerCase().contains(query) ||
          word.translation.toLowerCase().contains(query);
    }).toList();

    final userWords = customWords
        .where((word) {
      if (query.isEmpty) return true;

      return word.english.toLowerCase().contains(query) ||
          word.translation.toLowerCase().contains(query);
    })
        .map(
          (word) => Word(
        english: word.english,
        transcription: word.transcription,
        translation: word.translation,
        example: word.example,
        exampleTranslation: word.exampleTranslation,
      ),
    )
        .toList();

    for (final userWord in userWords) {
      if (!builtInWords.any(
            (word) =>
        word.english.toLowerCase() ==
            userWord.english.toLowerCase(),
      )) {
        builtInWords.add(userWord);
      }
    }

    return builtInWords;
  }

  bool isCustomWord(Word word) {
    return customWords.any(
          (item) =>
      item.english.toLowerCase() ==
          word.english.toLowerCase(),
    );
  }

  CustomWord? findCustomWord(Word word) {
    try {
      return customWords.firstWhere(
            (item) =>
        item.english.toLowerCase() ==
            word.english.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> openWordDetails(Word word) async {
    final customWord = findCustomWord(word);

    if (customWord != null) {
      final result = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return CustomWordDetailsSheet(word: customWord);
        },
      );

      if (!mounted) return;

      if (result == 'edit') {
        await openWordForm(existingWord: customWord);

      } else if (result == 'delete') {
        // Сначала удаляем копии слова из всех колод.
        final deckService = UserDeckService();

        await deckService.removeCustomWordFromDecks(
          customWord.id,
        );

        // Затем удаляем исходное слово и его фотографию.
        await customWordService.removeWord(
          customWord.id,
        );

        await loadCustomWords();
      }

    } else {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return WordDetailsSheet(word: word);
        },
      );
    }
  }

  Future<void> openWordForm({CustomWord? existingWord}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF9F2),
      builder: (context) {
        return CustomWordFormSheet(
          existingWord: existingWord,
        );
      },
    );

    if (saved == true) {
      await loadCustomWords();
    }
  }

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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Английский словарь',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: () => openWordForm(),
                icon: const Icon(Icons.add_rounded),
                tooltip: 'Добавить своё слово',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFE99A56),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Находите новые слова и добавляйте собственные',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF806D5D),
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
                onlineEntry = null;
                onlineError = null;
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
                    onlineEntry = null;
                    onlineError = null;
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
                child: CircularProgressIndicator(strokeWidth: 2),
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

          if (onlineEntry != null) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => openOnlineWordDetails(onlineEntry!),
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

          const SizedBox(height: 16),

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
                    'Попробуйте изменить запрос или добавьте слово самостоятельно',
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
              separatorBuilder: (context, index) =>
              const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final word = results[index];
                final customWord = findCustomWord(word);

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
                    leading: customWord?.imagePath != null &&
                        File(customWord!.imagePath!).existsSync()
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(customWord.imagePath!),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    )
                        : null,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          if (isCustomWord(word))
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text(
                                'Моё слово',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFE99A56),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFE99A56),
                    ),
                    onTap: () => openWordDetails(word),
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

class CustomWordFormSheet extends StatefulWidget {
  final CustomWord? existingWord;

  const CustomWordFormSheet({
    super.key,
    this.existingWord,
  });

  @override
  State<CustomWordFormSheet> createState() =>
      _CustomWordFormSheetState();
}

class _CustomWordFormSheetState extends State<CustomWordFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController englishController;
  late final TextEditingController transcriptionController;
  late final TextEditingController translationController;
  late final TextEditingController exampleController;
  late final TextEditingController exampleTranslationController;

  final CustomWordService service = CustomWordService();
  final ImagePicker imagePicker = ImagePicker();

  XFile? selectedImage;
  bool removeExistingImage = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final word = widget.existingWord;

    englishController = TextEditingController(text: word?.english ?? '');
    transcriptionController =
        TextEditingController(text: word?.transcription ?? '');
    translationController =
        TextEditingController(text: word?.translation ?? '');
    exampleController = TextEditingController(text: word?.example ?? '');
    exampleTranslationController =
        TextEditingController(text: word?.exampleTranslation ?? '');
  }

  @override
  void dispose() {
    englishController.dispose();
    transcriptionController.dispose();
    translationController.dispose();
    exampleController.dispose();
    exampleTranslationController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );

    if (image != null && mounted) {
      setState(() {
        selectedImage = image;
        removeExistingImage = false;
      });
    }
  }

  Future<void> saveWord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    try {
      String? imagePath = widget.existingWord?.imagePath;

      if (selectedImage != null) {
        imagePath = await service.saveImage(selectedImage!.path);

        if (widget.existingWord?.imagePath != null) {
          await service.deleteImage(widget.existingWord!.imagePath);
        }
      } else if (removeExistingImage) {
        await service.deleteImage(imagePath);
        imagePath = null;
      }

      if (widget.existingWord == null) {
        final newWord = CustomWord(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          english: englishController.text.trim(),
          transcription: transcriptionController.text.trim(),
          translation: translationController.text.trim(),
          example: exampleController.text.trim(),
          exampleTranslation: exampleTranslationController.text.trim(),
          imagePath: imagePath,
        );

        final added = await service.addWord(newWord);

        if (!added) {
          if (!mounted) return;

          setState(() {
            isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Такое английское слово уже есть в словаре.'),
            ),
          );
          return;
        }
      } else {
        final updatedWord = widget.existingWord!.copyWith(
          english: englishController.text.trim(),
          transcription: transcriptionController.text.trim(),
          translation: translationController.text.trim(),
          example: exampleController.text.trim(),
          exampleTranslation: exampleTranslationController.text.trim(),
          imagePath: imagePath,
          removeImage: removeExistingImage,
        );


        await service.updateWord(updatedWord);

        // Обновляем это слово во всех колодах,
        // в которые оно ранее было добавлено.
        final deckService = UserDeckService();

        await deckService.updateCustomWordInDecks(
          updatedWord,
        );

      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось сохранить слово: $e')),
      );
    }
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        validator: requiredField
            ? (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Заполни это поле';
          }
          return null;
        }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oldImagePath = widget.existingWord?.imagePath;

    Widget? imagePreview;

    if (selectedImage != null) {
      imagePreview = Image.file(
        File(selectedImage!.path),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else if (oldImagePath != null &&
        !removeExistingImage &&
        File(oldImagePath).existsSync()) {
      imagePreview = Image.file(
        File(oldImagePath),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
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

                const SizedBox(height: 22),

                Text(
                  widget.existingWord == null
                      ? 'Новое слово'
                      : 'Редактирование слова',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),

                const SizedBox(height: 20),

                buildTextField(
                  controller: englishController,
                  label: 'Английское слово *',
                  requiredField: true,
                ),

                buildTextField(
                  controller: transcriptionController,
                  label: 'Транскрипция',
                ),

                buildTextField(
                  controller: translationController,
                  label: 'Перевод *',
                  requiredField: true,
                ),

                buildTextField(
                  controller: exampleController,
                  label: 'Пример на английском',
                  maxLines: 2,
                ),

                buildTextField(
                  controller: exampleTranslationController,
                  label: 'Перевод примера',
                  maxLines: 2,
                ),

                const SizedBox(height: 4),

                if (imagePreview != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imagePreview,
                  ),
                  const SizedBox(height: 8),
                ],

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: pickImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Выбрать фото'),
                      ),
                    ),
                    if (imagePreview != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            selectedImage = null;
                            removeExistingImage = true;
                          });
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Убрать фото',
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveWord,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE99A56),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isSaving
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : Text(
                      widget.existingWord == null
                          ? 'Добавить слово'
                          : 'Сохранить изменения',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class CustomWordDetailsSheet extends StatelessWidget {
  final CustomWord word;

  const CustomWordDetailsSheet({
    super.key,
    required this.word,
  });

  Future<void> _addToDeck(BuildContext context) async {
    final deckService = UserDeckService();

    // Загружаем пользовательские колоды.
    final userDecks = await deckService.loadDecks();

    if (!context.mounted) return;

    // Показываем список готовых и пользовательских колод.
    final selectedDeckId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFFFF9F2),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Выберите колоду',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
                const SizedBox(height: 16),

                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      const Text(
                        'Готовые колоды',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF806D5D),
                        ),
                      ),
                      const SizedBox(height: 8),

                      ...decks.map(
                            (deck) => ListTile(
                          leading: Icon(
                            deck.icon,
                            color: const Color(0xFFE99A56),
                          ),
                          title: Text(deck.name),
                          subtitle: Text(deck.description),
                          onTap: () {
                            Navigator.pop(
                              sheetContext,
                              'builtin:${deck.name}',
                            );
                          },
                        ),
                      ),

                      if (userDecks.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Divider(),
                        const Text(
                          'Мои колоды',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF806D5D),
                          ),
                        ),
                        const SizedBox(height: 8),

                        ...userDecks.map(
                              (deck) => ListTile(
                            leading: const Icon(
                              Icons.folder_rounded,
                              color: Color(0xFFE99A56),
                            ),
                            title: Text(deck.name),
                            subtitle: Text(deck.description),
                            onTap: () {
                              Navigator.pop(
                                sheetContext,
                                deck.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedDeckId == null || !context.mounted) return;

    // Сохраняем слово вместе с фотографией и ID.
    final added = await deckService.addWordToDeck(
      deckId: selectedDeckId,
      english: word.english,
      transcription: word.transcription,
      translation: word.translation,
      example: word.example,
      exampleTranslation: word.exampleTranslation,
      customWordId: word.id,
      imagePath: word.imagePath,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Слово добавлено в колоду'
              : 'Это слово уже есть в выбранной колоде',
        ),
        backgroundColor: added
            ? const Color(0xFF806D5D)
            : Colors.orange.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = word.imagePath != null &&
        File(word.imagePath!).existsSync();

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

              const SizedBox(height: 24),

              if (hasImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.file(
                    File(word.imagePath!),
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
              ],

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

              if (word.transcription.isNotEmpty) ...[
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    word.transcription,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF806D5D),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              const Text(
                'Перевод',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),

              const SizedBox(height: 10),
              _detailBox(word.translation),

              if (word.example.isNotEmpty) ...[
                const SizedBox(height: 22),
                const Text(
                  'Пример употребления',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
                const SizedBox(height: 10),
                _detailBox(word.example),
              ],

              if (word.exampleTranslation.isNotEmpty) ...[
                const SizedBox(height: 10),
                _detailBox(word.exampleTranslation),
              ],

              const SizedBox(height: 24),

              // Новая кнопка добавления в колоду.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _addToDeck(context),
                  icon: const Icon(Icons.add_to_photos_outlined),
                  label: const Text('Добавить в колоду'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF694832),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, 'edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Редактировать'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE99A56),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'delete'),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Удалить слово'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Закрыть'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailBox(String text) {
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
          fontSize: 17,
          color: Color(0xFF694832),
        ),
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

  Future<void> addToDeck(BuildContext context) async {
    final service = UserDeckService();
    final userDecks = await service.loadDecks();

    if (!context.mounted) return;

    final selectedDeckId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFFFF9F2),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Выбери колоду',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Готовые колоды',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF806D5D),
                  ),
                ),
              ),
              ...decks.map(
                    (deck) => ListTile(
                  leading: const Icon(
                    Icons.folder_outlined,
                    color: Color(0xFFE99A56),
                  ),
                  title: Text(deck.name),
                  onTap: () => Navigator.pop(
                    sheetContext,
                    'builtin:${deck.name}',
                  ),
                ),
              ),
              if (userDecks.isNotEmpty) ...[
                const Divider(),
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Мои колоды',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF806D5D),
                    ),
                  ),
                ),
                ...userDecks.map(
                      (deck) => ListTile(
                    leading: const Icon(
                      Icons.folder_rounded,
                      color: Color(0xFFE99A56),
                    ),
                    title: Text(deck.name),
                    onTap: () => Navigator.pop(
                      sheetContext,
                      deck.id,
                    ),
                  ),
                ),
              ],
              if (userDecks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Сначала создай собственную колоду на вкладке «Колоды».',
                  ),
                ),
            ],
          ),
        );
      },
    );

    if (selectedDeckId == null || !context.mounted) return;

    final added = await service.addWordToDeck(
      deckId: selectedDeckId,
      english: entry.word,
      transcription: entry.pronunciation,
      translation: entry.translations.join(', '),
      example: entry.examples.isNotEmpty
          ? entry.examples.first
          : '',
      exampleTranslation: '',
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Слово добавлено в колоду'
              : 'Это слово уже есть в выбранной колоде',
        ),
      ),
    );
  }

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
                child: ElevatedButton.icon(
                  onPressed: () => addToDeck(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Добавить в колоду'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE99A56),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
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
    final hasImage = word.imagePath != null &&
        File(word.imagePath!).existsSync();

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
              height: hasImage ? 390 : 280,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      if (hasImage) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            File(word.imagePath!),
                            width: double.infinity,
                            height: 110,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      Text(
                        word.english,
                        textAlign: TextAlign.center,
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
                          Flexible(
                            child: Text(
                              word.transcription,
                              style: const TextStyle(fontSize: 18),
                            ),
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
                          textAlign: TextAlign.center,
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


class DecksScreen extends StatefulWidget {
  final void Function(List<Word>) onStartStudy;

  const DecksScreen({
    super.key,
    required this.onStartStudy,
  });

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  final UserDeckService service = UserDeckService();

  List<UserDeck> userDecks = [];
  List<SavedDeckWord> savedWords = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final decks = await service.loadDecks();
    final words = await service.loadWords();

    if (!mounted) return;

    setState(() {
      userDecks = decks;
      savedWords = words;
      isLoading = false;
    });
  }

  Future<void> createDeck() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Новая колода'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Название колоды',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Описание',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      await service.createDeck(
        name: nameController.text,
        description: descriptionController.text,
      );
      await loadData();
    }

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> editDeck(UserDeck deck) async {
    final nameController = TextEditingController(text: deck.name);
    final descriptionController =
    TextEditingController(text: deck.description);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Редактировать колоду'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Название',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Описание',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      await service.updateDeck(
        deck.copyWith(
          name: nameController.text.trim(),
          description: descriptionController.text.trim(),
        ),
      );
      await loadData();
    }

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> deleteDeck(UserDeck deck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить колоду?'),
        content: Text(
          'Колода «${deck.name}» и все добавленные в неё слова будут удалены.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await service.deleteDeck(deck.id);
      await loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: createDeck,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Создать колоду'),
          ),
        ),
        const SizedBox(height: 20),

        const Text(
          'Мои колоды',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),
        const SizedBox(height: 12),

        if (userDecks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Пока нет собственных колод.'),
          ),

        ...userDecks.map((deck) {
          final count = savedWords
              .where((word) => word.deckId == deck.id)
              .length;

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFE8D0),
                child: Icon(
                  Icons.folder_rounded,
                  color: Color(0xFFE99A56),
                ),
              ),
              title: Text(
                deck.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF694832),
                ),
              ),
              subtitle: Text(
                '${deck.description}\n$count слов',
              ),
              isThreeLine: true,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDeckDetailScreen(
                      deck: deck,
                      onStartStudy: widget.onStartStudy,
                    ),
                  ),
                );
                await loadData();
              },
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') editDeck(deck);
                  if (value == 'delete') deleteDeck(deck);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Редактировать'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Удалить'),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 24),
        const Text(
          'Готовые колоды',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),
        const SizedBox(height: 12),

        ...decks.map((deck) {
          final extraCount = savedWords
              .where((word) =>
          word.deckId == 'builtin:${deck.name}')
              .length;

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
              subtitle: Text(
                '${deck.description}\n${deck.wordCount + extraCount} слов',
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeckDetailScreen(
                      deck: deck,
                      onStartStudy: widget.onStartStudy,
                    ),
                  ),
                );
                await loadData();
              },
            ),
          );
        }),
      ],
    );
  }
}


class DeckDetailScreen extends StatefulWidget {
  final Deck deck;
  final void Function(List<Word>) onStartStudy;

  const DeckDetailScreen({
    super.key,
    required this.deck,
    required this.onStartStudy,
  });

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  final UserDeckService service = UserDeckService();

  List<SavedDeckWord> savedWords = [];
  List<Word> builtInWords = [];

  bool isLoading = true;

  String get deckId => 'builtin:${widget.deck.name}';

  String get deckAssetPath {
    switch (widget.deck.name) {
      case 'Travel & Airport':
        return 'assets/decks/travel_airport.json';

      case 'Business & Tech':
        return 'assets/decks/business_tech.json';

      case 'Phrasal Verbs':
        return 'assets/decks/phrasal_verbs.json';

      case 'Oxford 3000':
        return 'assets/decks/oxford_3000.json';

      default:
        throw Exception('Неизвестная колода: ${widget.deck.name}');
    }
  }

  @override
  void initState() {
    super.initState();
    loadWords();
  }

  Future<void> loadWords() async {
    try {
      // Загружаем встроенные слова из JSON
      final jsonString = await rootBundle.loadString(deckAssetPath);

      final List<dynamic> jsonData = jsonDecode(jsonString);

      final loadedBuiltInWords = jsonData.map((item) {
        return Word(
          english: item['english'],
          transcription: item['transcription'],
          translation: item['translation'],
          example: item['example'],
          exampleTranslation: item['exampleTranslation'],
        );
      }).toList();

      // Загружаем пользовательские слова
      final result = await service.loadWordsForDeck(deckId);

      if (!mounted) return;

      setState(() {
        builtInWords = loadedBuiltInWords;
        savedWords = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка загрузки слов колоды: $e'),
        ),
      );
    }
  }

  List<Word> get deckWords {
    final customWords = savedWords.map((item) {
      return Word(
        english: item.english,
        transcription: item.transcription,
        translation: item.translation,
        example: item.example,
        exampleTranslation: item.exampleTranslation,
        imagePath: item.imagePath,
      );
    }).toList();

    final result = [...builtInWords];

    for (final customWord in customWords) {
      if (!result.any(
            (word) =>
        word.english.toLowerCase() ==
            customWord.english.toLowerCase(),
      )) {
        result.add(customWord);
      }
    }

    return result;
  }

  Future<void> removeWord(String english) async {
    await service.removeWordFromDeck(
      deckId: deckId,
      english: english,
    );

    await loadWords();
  }

  @override
  Widget build(BuildContext context) {
    final studyWords = deckWords;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.name),
        backgroundColor: const Color(0xFFFFF9F2),
        foregroundColor: const Color(0xFF694832),
      ),
      backgroundColor: const Color(0xFFFFF9F2),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: studyWords.isEmpty
                    ? null
                    : () {
                  Navigator.pop(context);
                  widget.onStartStudy(studyWords);
                },
                child: const Text('Начать обучение'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.deck.description,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF806D5D),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Слова: ${studyWords.length}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF694832),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: studyWords.length,
                itemBuilder: (context, index) {
                  final word = studyWords[index];

                  final isCustom = savedWords.any(
                        (item) =>
                    item.english.toLowerCase() ==
                        word.english.toLowerCase() &&
                        !builtInWords.any(
                              (builtIn) =>
                          builtIn.english.toLowerCase() ==
                              word.english.toLowerCase(),
                        ),
                  );

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: word.imagePath != null &&
                          File(word.imagePath!).existsSync()
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(word.imagePath!),
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      )
                          : const Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE99A56),
                      ),
                      title: Text(word.english),
                      subtitle: Text(
                        '${word.transcription}\n${word.translation}',
                      ),
                      isThreeLine: true,
                      trailing: isCustom
                          ? IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () =>
                            removeWord(word.english),
                      )
                          : null,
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


class UserDeckDetailScreen extends StatefulWidget {
  final UserDeck deck;
  final void Function(List<Word>) onStartStudy;

  const UserDeckDetailScreen({
    super.key,
    required this.deck,
    required this.onStartStudy,
  });

  @override
  State<UserDeckDetailScreen> createState() =>
      _UserDeckDetailScreenState();
}

class _UserDeckDetailScreenState extends State<UserDeckDetailScreen> {
  final UserDeckService service = UserDeckService();
  List<SavedDeckWord> savedWords = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWords();
  }

  Future<void> loadWords() async {
    final result = await service.loadWordsForDeck(widget.deck.id);

    if (!mounted) return;

    setState(() {
      savedWords = result;
      isLoading = false;
    });
  }

  Future<void> removeWord(String english) async {
    await service.removeWordFromDeck(
      deckId: widget.deck.id,
      english: english,
    );
    await loadWords();
  }

  @override
  Widget build(BuildContext context) {
    final studyWords = savedWords.map((item) {
      return Word(
        english: item.english,
        transcription: item.transcription,
        translation: item.translation,
        example: item.example,
        exampleTranslation: item.exampleTranslation,
        imagePath: item.imagePath,
      );
    }).toList();


    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.name),
        backgroundColor: const Color(0xFFFFF9F2),
        foregroundColor: const Color(0xFF694832),
      ),
      backgroundColor: const Color(0xFFFFF9F2),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: studyWords.isEmpty
                    ? null
                    : () {
                  Navigator.pop(context);
                  widget.onStartStudy(studyWords);
                },
                child: const Text('Начать обучение'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.deck.description,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF806D5D),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Слова: ${studyWords.length}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF694832),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: studyWords.isEmpty
                  ? const Center(
                child: Text(
                  'В этой колоде пока нет слов.\nДобавь слова из онлайн-словаря.',
                  textAlign: TextAlign.center,
                ),
              )
                  : ListView.builder(
                itemCount: studyWords.length,
                itemBuilder: (context, index) {
                  final word = studyWords[index];

                  return Card(
                    color: Colors.white,
                    child: ListTile(

                      leading: word.imagePath != null &&
                          File(word.imagePath!).existsSync()
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(word.imagePath!),
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      )
                          : const Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE99A56),
                      ),

                      title: Text(word.english),
                      subtitle: Text(
                        '${word.transcription}\n${word.translation}',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () =>
                            removeWord(word.english),
                      ),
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



