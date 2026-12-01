
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
        const Card(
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
                  'Пользователь LexiCards',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF694832),
                  ),
                ),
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
                subtitle: const Text('10 новых слов в день'),
                trailing: const Icon(Icons.chevron_right),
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
