import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/dashboard/dashboard_bloc.dart';
import '../auth/login_screen.dart';
import '../clients/clients_list_screen.dart';
import '../tools/tools_list_screen.dart';
import '../bookings/bookings_list_screen.dart';
import '../bookings/voice_booking_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc()..add(DashboardLoadRequested()),
      child: Scaffold(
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
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading || state is DashboardInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is DashboardError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Нет связи с сервером',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<DashboardBloc>().add(DashboardLoadRequested()),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            }
            if (state is DashboardLoaded) {
              final d = state.dashboard;
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<DashboardBloc>().add(DashboardRefreshRequested());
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
                      // Stats cards
                      Row(
                        children: [
                          _StatCard(
                            icon: Icons.calendar_today,
                            title: 'Активных',
                            value: '${d.activeBookings}',
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            icon: Icons.people,
                            title: 'Клиентов',
                            value: '${d.totalClients}',
                            color: Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StatCard(
                            icon: Icons.build,
                            title: 'Доступно',
                            value: '${d.availableTools}/${d.totalTools}',
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 12),
                          _StatCard(
                            icon: Icons.attach_money,
                            title: 'Выручка',
                            value: '₸${_fmt(d.monthRevenue)}',
                            color: Colors.purple,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Quick actions
                      const Text(
                        'Быстрые действия',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _QuickActionButton(
                        icon: Icons.add_circle,
                        label: 'Новое бронирование',
                        color: Colors.orange,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const VoiceBookingScreen()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.person_add,
                        label: 'Новый клиент',
                        color: Colors.green,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ClientsListScreen()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.build_circle,
                        label: 'Добавить инструмент',
                        color: Colors.blue,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ToolsListScreen()),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Recent bookings
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Последние бронирования',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const BookingsListScreen()),
                            ),
                            child: const Text('Все'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (d.recentBookings.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.calendar_today, size: 40, color: Colors.grey[400]),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Нет бронирований',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...d.recentBookings.take(5).map((b) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: b.statusColor,
                                  child: const Icon(Icons.calendar_today,
                                      color: Colors.white, size: 18),
                                ),
                                title: Text(
                                  b.clientName ?? b.clientId,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  '${b.toolName ?? b.toolId} • ${_fmtDate(b.startDate)}',
                                ),
                                trailing: b.totalPrice != null
                                    ? Text(
                                        '₸${b.totalPrice!.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold))
                                    : null,
                              ),
                            )),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }

  static String _fmtDate(DateTime d) =>
      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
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
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
