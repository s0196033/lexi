import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int dailyGoal = 10;
  String userName = 'Пользователь LexiCards';

  @override
  void initState() {
    super.initState();
    loadDailyGoal();
    loadUserName();
  }

  Future<void> loadDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      dailyGoal = prefs.getInt('daily_goal') ?? 10;
    });
  }
  Future<void> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      userName = prefs.getString('user_name') ?? 'Пользователь LexiCards';
    });
  }

  Future<void> saveUserName(String value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('user_name', value);

    setState(() {
      userName = value;
    });
  }
  Future<void> saveDailyGoal(int value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('daily_goal', value);

    setState(() {
      dailyGoal = value;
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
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
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFFFFE8D0),
                  child: Icon(
                    Icons.person_rounded,
                    size: 45,
                    color: Color(0xFFE99A56),
                  ),
                ),
                SizedBox(height: 12),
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
                SizedBox(height: 4),
                Text(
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
                            const Text('Сколько новых слов вы хотите изучать в день?'),
                            const SizedBox(height: 16),
                            ...[5, 10, 15, 20, 30].map(
                                  (goal) => RadioListTile<int>(
                                title: Text('$goal слов'),
                                value: goal,
                                groupValue: dailyGoal,
                                onChanged: (value) {
                                  if (value != null) {
                                    saveDailyGoal(value);
                                    Navigator.pop(context);
                                  }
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

        const Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFFE99A56),
            ),
            title: Text('Напоминания'),
            subtitle: Text('Скоро появится'),
            trailing: Icon(Icons.lock_outline),
          ),
        ),
      ],
    );
  }
}
