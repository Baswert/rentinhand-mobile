import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
// ignore: unused_import (for future user display)
import '../auth/login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RentInHand'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // TODO: refresh dashboard data from API
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Добро пожаловать! 👋',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              // Quick stats cards
              Row(
                children: [
                  _StatCard(
                    icon: Icons.calendar_today,
                    title: 'Бронирований',
                    value: '—',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    icon: Icons.people,
                    title: 'Клиентов',
                    value: '—',
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _StatCard(
                    icon: Icons.build,
                    title: 'Инструментов',
                    value: '—',
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    icon: Icons.attach_money,
                    title: 'Выручка',
                    value: '—',
                    color: Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Быстрые действия',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _QuickActionButton(
                icon: Icons.add_circle,
                label: 'Новое бронирование',
                color: Colors.orange,
                onTap: () {
                  // TODO: navigate to booking form
                },
              ),
              const SizedBox(height: 8),
              _QuickActionButton(
                icon: Icons.person_add,
                label: 'Новый клиент',
                color: Colors.green,
                onTap: () {
                  // TODO: navigate to client form
                },
              ),
              const SizedBox(height: 8),
              _QuickActionButton(
                icon: Icons.build_circle,
                label: 'Добавить инструмент',
                color: Colors.blue,
                onTap: () {
                  // TODO: navigate to tool form
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Последние бронирования',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              // Placeholder — will be filled in Stage 3
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today, color: Colors.orange),
                  title: const Text('Бронирования появятся здесь'),
                  subtitle: const Text('Данные загрузятся после интеграции с API'),
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
      ),
      // ✅ Voice AI button — главная кнопка приложения
      floatingActionButton: FloatingActionButton.large(
        onPressed: () {
          // TODO: navigate to voice booking screen (Stage 4)
        },
        backgroundColor: Colors.orange,
        child: const Icon(Icons.mic, size: 36, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
