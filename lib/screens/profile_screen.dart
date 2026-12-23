
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/notification_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int dailyGoal = 10;
  String userName = 'Пользователь LexiCards';

  bool remindersEnabled = false;
  int reminderHour = 19;
  int reminderMinute = 0;

  @override
  void initState() {
    super.initState();
    loadDailyGoal();
    loadUserName();
    loadReminderSettings();
  }

  Future<void> loadDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      dailyGoal = prefs.getInt('daily_goal') ?? 10;
    });
  }

  Future<void> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      userName = prefs.getString('user_name') ?? 'Пользователь LexiCards';
    });
  }

  Future<void> loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final enabled = prefs.getBool('reminders_enabled') ?? false;
    final hour = prefs.getInt('reminder_hour') ?? 19;
    final minute = prefs.getInt('reminder_minute') ?? 0;

    if (!mounted) return;

    setState(() {
      remindersEnabled = enabled;
      reminderHour = hour;
      reminderMinute = minute;
    });

    if (enabled) {
      await NotificationService.scheduleDailyReminder(
        hour: hour,
        minute: minute,
      );
    }
  }

  Future<void> saveUserName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', value);

    if (!mounted) return;

    setState(() {
      userName = value;
    });
  }

  Future<void> saveDailyGoal(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_goal', value);

    if (!mounted) return;

    setState(() {
      dailyGoal = value;
    });
  }

  Future<void> toggleReminders(bool value) async {
    if (value) {
      final permissionGranted =
      await NotificationService.requestPermission();

      if (!permissionGranted) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Разрешите уведомления в настройках телефона.',
            ),
          ),
        );
        return;
      }

      await NotificationService.scheduleDailyReminder(
        hour: reminderHour,
        minute: reminderMinute,
      );
    } else {
      await NotificationService.cancelDailyReminder();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reminders_enabled', value);

    if (!mounted) return;

    setState(() {
      remindersEnabled = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Ежедневные напоминания включены.'
              : 'Напоминания выключены.',
        ),
      ),
    );
  }

  Future<void> selectReminderTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: reminderHour,
        minute: reminderMinute,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
      helpText: 'Выберите время напоминания',
      cancelText: 'Отмена',
      confirmText: 'Сохранить',
    );

    if (selectedTime == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('reminder_hour', selectedTime.hour);
    await prefs.setInt('reminder_minute', selectedTime.minute);

    if (remindersEnabled) {
      await NotificationService.scheduleDailyReminder(
        hour: selectedTime.hour,
        minute: selectedTime.minute,
      );
    }

    if (!mounted) return;

    setState(() {
      reminderHour = selectedTime.hour;
      reminderMinute = selectedTime.minute;
    });
  }

  Future<void> editUserName() async {
    final controller = TextEditingController(text: userName);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Изменить имя'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Ваше имя',
              hintText: 'Введите имя',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );

    if (newName != null && newName.isNotEmpty) {
      await saveUserName(newName);
    }

    controller.dispose();
  }
  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final reminderTime =
        '${reminderHour.toString().padLeft(2, '0')}:'
        '${reminderMinute.toString().padLeft(2, '0')}';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Мой профиль',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),

        const SizedBox(height: 24),

        // Аватар и имя пользователя
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFFFFE8D0),
                  child: Icon(
                    Icons.person_rounded,
                    size: 45,
                    color: Color(0xFFE99A56),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: editUserName,
                  icon: const Icon(
                    Icons.edit_rounded,
                    size: 18,
                  ),
                  label: const Text('Изменить имя'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE99A56),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Продолжайте изучать английский!',
                  style: TextStyle(
                    color: Color(0xFF806D5D),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Настройки обучения',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),

        const SizedBox(height: 12),

        Card(
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.flag_rounded,
                  color: Color(0xFFE99A56),
                ),
                title: const Text('Дневная цель'),
                subtitle: Text('$dailyGoal новых слов в день'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Дневная цель'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Сколько новых слов вы хотите изучать в день?',
                            ),
                            const SizedBox(height: 16),
                            ...[5, 10, 15, 20, 30].map(
                                  (goal) => ListTile(
                                title: Text('$goal слов'),
                                trailing: Icon(
                                  dailyGoal == goal
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: const Color(0xFFE99A56),
                                ),
                                onTap: () {
                                  saveDailyGoal(goal);
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),

              const Divider(height: 1),

              const ListTile(
                leading: Icon(
                  Icons.language_rounded,
                  color: Color(0xFFE99A56),
                ),
                title: Text('Изучаемый язык'),
                subtitle: Text('Английский'),
              ),

              const Divider(height: 1),

              const ListTile(
                leading: Icon(
                  Icons.translate_rounded,
                  color: Color(0xFFE99A56),
                ),
                title: Text('Язык перевода'),
                subtitle: Text('Русский'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Дополнительно',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF694832),
          ),
        ),

        const SizedBox(height: 12),

        Card(
          color: Colors.white,
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFFE99A56),
                ),
                title: const Text('Напоминания'),
                subtitle: Text(
                  remindersEnabled
                      ? 'Ежедневно в $reminderTime'
                      : 'Напоминания выключены',
                ),
                value: remindersEnabled,
                activeThumbColor: const Color(0xFFE99A56),
                onChanged: toggleReminders,
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFFE99A56),
                ),
                title: const Text('Время напоминания'),
                subtitle: Text(reminderTime),
                trailing: const Icon(Icons.chevron_right),
                onTap: selectReminderTime,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: signOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Выйти из аккаунта'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF694832),
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(
                color: Color(0xFFE99A56),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
