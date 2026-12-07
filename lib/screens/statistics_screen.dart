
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

  static const Color accentColor = Color(0xFFE99A56);
  static const Color unknownColor = Color(0xFFD8B99D);
  static const Color textColor = Color(0xFF694832);
  static const Color secondaryColor = Color(0xFF806D5D);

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

  // Доля ответов "Знаю" в процентах
  int get knownPercentage {
    if (totalAnswers == 0) return 0;

    return (knownAnswers / totalAnswers * 100).round();
  }

  // Получение статистики за последние 7 дней
  List<DailyActivity> get weeklyActivity {
    final now = DateUtils.dateOnly(DateTime.now());

    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));

      final dayEvents = historyList.where((event) {
        return DateUtils.isSameDay(event.reviewedAt, date);
      }).toList();

      return DailyActivity(
        date: date,
        known: dayEvents.where((event) => event.isKnown).length,
        unknown: dayEvents.where((event) => !event.isKnown).length,
      );
    });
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
              color: accentColor,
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
                      color: secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: textColor,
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

  // Цветной элемент легенды графика
  Widget buildLegendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: secondaryColor,
          ),
        ),
      ],
    );
  }

  // График активности за неделю
  Widget buildActivityChart() {
    final activity = weeklyActivity;

    final maxAnswers = activity.fold<int>(
      0,
          (max, day) => day.total > max ? day.total : max,
    );

    final scale = maxAnswers == 0 ? 1 : maxAnswers;

    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Активность за неделю',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Количество ответов по дням',
              style: TextStyle(
                fontSize: 13,
                color: secondaryColor,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildLegendItem('Знаю', accentColor),
                const SizedBox(width: 20),
                buildLegendItem('Не знаю', unknownColor),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: activity.map((day) {
                final knownHeight =
                    day.known / scale * 100;

                final unknownHeight =
                    day.unknown / scale * 100;

                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        day.total.toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        height: 110,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              width: 9,
                              height: knownHeight,
                              decoration: const BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),

                            const SizedBox(width: 3),

                            Container(
                              width: 9,
                              height: unknownHeight,
                              decoration: const BoxDecoration(
                                color: unknownColor,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        getWeekdayName(day.date.weekday),
                        style: const TextStyle(
                          fontSize: 11,
                          color: secondaryColor,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Краткое название дня недели
  String getWeekdayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Пн';
      case 2:
        return 'Вт';
      case 3:
        return 'Ср';
      case 4:
        return 'Чт';
      case 5:
        return 'Пт';
      case 6:
        return 'Сб';
      case 7:
        return 'Вс';
      default:
        return '';
    }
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
            color: textColor,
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
            color: textColor,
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

        buildStatCard(
          'Доля ответов «Знаю», %',
          knownPercentage,
          Icons.percent_rounded,
        ),

        const SizedBox(height: 20),

        buildActivityChart(),

        const SizedBox(height: 20),
      ],
    );
  }
}

// Данные активности за один день
class DailyActivity {
  final DateTime date;
  final int known;
  final int unknown;

  DailyActivity({
    required this.date,
    required this.known,
    required this.unknown,
  });

  int get total => known + unknown;
}
