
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
      IconData icon, {
        Color color = accentColor,
      }) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 150,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF694832).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            softWrap: true,
            style: const TextStyle(
              fontSize: 12,
              height: 1.2,
              color: secondaryColor,
            ),
          ),
        ],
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

        const SizedBox(height: 6),

        const Text(
        'Ваши результаты изучения английского',
        style: TextStyle(
        fontSize: 13,
        color: secondaryColor,
        ),
        ),

        const SizedBox(height: 18),

        GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: [
        buildStatCard(
        'Изучено слов',
        studiedWords,
        Icons.menu_book_rounded,
        ),
        buildStatCard(
        'К повторению',
        wordsDue,
        Icons.replay_rounded,
        color: unknownColor,
        ),
        buildStatCard(
        'Успешные повторы',
        successfulRepetitions,
        Icons.trending_up_rounded,
        ),
        buildStatCard(
        'Всего ответов',
        totalAnswers,
        Icons.history_rounded,
        color: secondaryColor,
        ),
        ],
        ),

        const SizedBox(height: 26),

        const Text(
        'История обучения',
        style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: textColor,
        ),
        ),

        const SizedBox(height: 6),

        const Text(
        'Как вы справляетесь с карточками',
        style: TextStyle(
        fontSize: 13,
        color: secondaryColor,
        ),
        ),

        const SizedBox(height: 16),

        Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
        const Text(
        'Правильные ответы',
        style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: textColor,
        ),
        ),
        Text(
        '$knownPercentage%',
        style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: accentColor,
        ),
        ),
        ],
        ),

        const SizedBox(height: 12),

        ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LinearProgressIndicator(
        value: totalAnswers == 0
        ? 0
        : knownAnswers / totalAnswers,
        minHeight: 10,
        backgroundColor: unknownColor.withValues(alpha: 0.5),
        valueColor:
        const AlwaysStoppedAnimation<Color>(accentColor),
        ),
        ),

        const SizedBox(height: 18),

        Row(
        children: [
        Expanded(
        child: _historyValue(
        'Знаю',
        knownAnswers,
        accentColor,
        Icons.check_circle_rounded,
        ),
        ),
        const SizedBox(width: 12),
        Expanded(
        child: _historyValue(
        'Не знаю',
        unknownAnswers,
        unknownColor,
        Icons.cancel_rounded,
        ),
        ),
        ],
        ),
        ],
        ),
        ),

        const SizedBox(height: 22),

        buildActivityChart(),

        const SizedBox(height: 20),
        ],
        );
        }
Widget _historyValue(
String title,
int value,
Color color,
IconData icon,
) {
return Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: color.withValues(alpha: 0.5),
borderRadius: BorderRadius.circular(14),
),
child: Row(
children: [
Icon(icon, color: color, size: 20),
const SizedBox(width: 8),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
value.toString(),
style: const TextStyle(
fontSize: 19,
fontWeight: FontWeight.bold,
color: textColor,
),
),
Text(
title,
style: const TextStyle(
fontSize: 12,
color: secondaryColor,
),
),
],
),
),
],
),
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
