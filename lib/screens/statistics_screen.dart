
import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../services/learning_history_service.dart';

import '../models/word_progress.dart';
import '../models/learning_event.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final ProgressService progressService = ProgressService();
  final LearningHistoryService historyService =
  LearningHistoryService();

  List<WordProgress> progressList = [];
  List<LearningEvent> historyList = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    final progress = await progressService.loadProgress();
    final history = await historyService.loadEvents();

    if (!mounted) return;

    setState(() {
      progressList = progress;
      historyList = history;
      isLoading = false;
    });
  }

  // Количество слов, для которых сохранён прогресс
  int get studiedWords {
    return progressList.length;
  }

  // Количество слов, ожидающих повторения
  int get wordsDue {
    final now = DateTime.now();

    return progressList.where((progress) {
      return !progress.nextReviewDate.isAfter(now);
    }).length;
  }

  // Сумма повторений в текущих сериях
  int get successfulRepetitions {
    return progressList.fold(
      0,
          (sum, progress) => sum + progress.repetitions,
    );
  }

  // Общее количество ответов
  int get totalAnswers {
    return historyList.length;
  }

  // Количество ответов "Знаю"
  int get knownAnswers {
    return historyList.where((event) => event.isKnown).length;
  }

  // Количество ответов "Не знаю"
  int get unknownAnswers {
    return historyList.where((event) => !event.isKnown).length;
  }

  Widget buildStatCard(
      String title,
      int value,
      IconData icon,
      ) {
    return Card(
      color: const Color(0xFFFFFFFF),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              icon,
              size: 36,
              color: const Color(0xFFE99A56),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF806D5D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF694832),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Мой прогресс',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),

        const SizedBox(height: 16),

        buildStatCard(
          'Изучено слов',
          studiedWords,
          Icons.menu_book_rounded,
        ),

        buildStatCard(
          'Ожидают повторения',
          wordsDue,
          Icons.replay_rounded,
        ),

        buildStatCard(
          'Успешные повторы в текущих сериях',
          successfulRepetitions,
          Icons.trending_up_rounded,
        ),

        const SizedBox(height: 20),

        const Text(
          'История обучения',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),

        const SizedBox(height: 16),

        buildStatCard(
          'Всего ответов',
          totalAnswers,
          Icons.history_rounded,
        ),

        buildStatCard(
          'Ответы «Знаю»',
          knownAnswers,
          Icons.check_circle_outline_rounded,
        ),

        buildStatCard(
          'Ответы «Не знаю»',
          unknownAnswers,
          Icons.cancel_outlined,
        ),
      ],
    );
  }
}
