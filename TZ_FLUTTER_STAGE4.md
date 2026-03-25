# TZ_FLUTTER_STAGE4 — Dashboard + Reports

**Проект:** `/root/.openclaw/workspace/projects/NEW_CRM_010326/mobile/rentinhand/`
**Этап:** 4/6 — Dashboard + Reports

## Цель

Real-time Dashboard с реальными данными из API + графики выручки и топ-инструментов.

---

## 1. Dashboard Repository

### lib/data/repositories/dashboard_repository.dart

```dart
class DashboardModel {
  final int activeBookings;
  final int totalClients;
  final int totalTools;
  final int availableTools;
  final double monthRevenue;
  final List<BookingModel> recentBookings;

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
    activeBookings: json['activeBookings'] ?? 0,
    totalClients: json['totalClients'] ?? 0,
    totalTools: json['totalTools'] ?? 0,
    availableTools: json['availableTools'] ?? 0,
    monthRevenue: (json['monthRevenue'] ?? 0).toDouble(),
    recentBookings: (json['recentBookings'] as List?)
        ?.map((j) => BookingModel.fromJson(j))
        .toList() ?? [],
  );
}

class DashboardRepository {
  final ApiClient _api = ApiClient();

  Future<DashboardModel> getDashboard() async {
    final resp = await _api.dio.get('/v2/mobile/dashboard');
    return DashboardModel.fromJson(resp.data);
  }
}
```

---

## 2. Reports Repository

### lib/data/repositories/reports_repository.dart

```dart
class RevenueData {
  final String label;
  final double value;
  const RevenueData(this.label, this.value);
}

class ToolPopularity {
  final String toolName;
  final int bookingsCount;
  final double revenue;
  const ToolPopularity({required this.toolName, required this.bookingsCount, required this.revenue});
}

class ReportsRepository {
  final ApiClient _api = ApiClient();

  Future<List<RevenueData>> getRevenueChart({String period = 'month'}) async {
    final resp = await _api.dio.get(
      '/v2/reports/revenue',
      queryParameters: {'period': period},
    );
    return (resp.data as List)
        .map((j) => RevenueData(j['label'] ?? '', (j['value'] ?? 0).toDouble()))
        .toList();
  }

  Future<List<ToolPopularity>> getTopTools({int limit = 5}) async {
    final resp = await _api.dio.get(
      '/v2/reports/top-tools',
      queryParameters: {'limit': limit},
    );
    return (resp.data as List)
        .map((j) => ToolPopularity(
          toolName: j['toolName'] ?? '',
          bookingsCount: j['bookingsCount'] ?? 0,
          revenue: (j['revenue'] ?? 0).toDouble(),
        ))
        .toList();
  }
}
```

---

## 3. Dashboard BLoC

### lib/presentation/blocs/dashboard/dashboard_bloc.dart

```dart
// Events
abstract class DashboardEvent extends Equatable {
  @override List<Object?> get props => [];
}
class DashboardLoadRequested extends DashboardEvent {}
class DashboardRefreshRequested extends DashboardEvent {}

// States
abstract class DashboardState extends Equatable {
  @override List<Object?> get props => [];
}
class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}
class DashboardLoaded extends DashboardState {
  final DashboardModel dashboard;
  const DashboardLoaded(this.dashboard);
  @override List<Object?> get props => [dashboard];
}
class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override List<Object?> get props => [message];
}

// Bloc
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository _repository;
  DashboardBloc({DashboardRepository? repository})
      : _repository = repository ?? DashboardRepository(),
        super(DashboardInitial()) {
    on<DashboardLoadRequested>((_, emit) async {
      emit(DashboardLoading());
      try {
        final data = await _repository.getDashboard();
        emit(DashboardLoaded(data));
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    });
    on<DashboardRefreshRequested>((_, emit) async {
      try {
        final data = await _repository.getDashboard();
        emit(DashboardLoaded(data));
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    });
  }
}
```

---

## 4. Reports BLoC

### lib/presentation/blocs/reports/reports_bloc.dart

```dart
// Events
abstract class ReportsEvent extends Equatable {
  @override List<Object?> get props => [];
}
class ReportsLoadRequested extends ReportsEvent {
  final String period;
  const ReportsLoadRequested({this.period = 'month'});
  @override List<Object?> get props => [period];
}

// States
abstract class ReportsState extends Equatable {
  @override List<Object?> get props => [];
}
class ReportsInitial extends ReportsState {}
class ReportsLoading extends ReportsState {}
class ReportsLoaded extends ReportsState {
  final List<RevenueData> revenue;
  final List<ToolPopularity> topTools;
  const ReportsLoaded({required this.revenue, required this.topTools});
  @override List<Object?> get props => [revenue, topTools];
}
class ReportsError extends ReportsState {
  final String message;
  const ReportsError(this.message);
  @override List<Object?> get props => [message];
}

// Bloc
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportsRepository _repository;
  ReportsBloc({ReportsRepository? repository})
      : _repository = repository ?? ReportsRepository(),
        super(ReportsInitial()) {
    on<ReportsLoadRequested>((event, emit) async {
      emit(ReportsLoading());
      try {
        final revenue = await _repository.getRevenueChart(period: event.period);
        final topTools = await _repository.getTopTools();
        emit(ReportsLoaded(revenue: revenue, topTools: topTools));
      } catch (e) {
        emit(ReportsError(e.toString()));
      }
    });
  }
}
```

---

## 5. Updated Dashboard Screen

**MODIFY:** `lib/presentation/screens/dashboard/dashboard_screen.dart`

Replace placeholder data with BlocBuilder + real data:

```dart
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc()..add(DashboardLoadRequested()),
      child: const _DashboardBody(),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading || state is DashboardInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is DashboardError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Ошибка загрузки', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => context.read<DashboardBloc>().add(DashboardLoadRequested()),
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
                  // Stats
                  Row(children: [
                    _StatCard(icon: Icons.calendar_today, title: 'Бронирований', value: '${d.activeBookings}', color: Colors.blue),
                    const SizedBox(width: 12),
                    _StatCard(icon: Icons.people, title: 'Клиентов', value: '${d.totalClients}', color: Colors.green),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    _StatCard(icon: Icons.build, title: 'Инструментов', value: '${d.availableTools}/${d.totalTools}', color: Colors.orange),
                    const SizedBox(width: 12),
                    _StatCard(icon: Icons.attach_money, title: 'Выручка', value: '₸${_fmt(d.monthRevenue)}', color: Colors.purple),
                  ]),
                  const SizedBox(height: 24),
                  // Quick actions (same as before)
                  const Text('Быстрые действия', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  // ... quick action cards ...
                  const SizedBox(height: 24),
                  // Recent bookings
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Последние бронирования', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () {}, child: const Text('Все')),
                    ],
                  ),
                  if (d.recentBookings.isEmpty)
                    const Card(child: ListTile(title: Text('Нет бронирований')))
                  else
                    ...d.recentBookings.take(3).map((b) => Card(
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: b.statusColor, child: const Icon(Icons.calendar_today, color: Colors.white, size: 18)),
                        title: Text(b.clientName ?? b.clientId),
                        subtitle: Text('${b.toolName ?? b.toolId} • ${_fmtDate(b.startDate)}'),
                        trailing: b.totalPrice != null ? Text('₸${b.totalPrice!.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)) : null,
                      ),
                    )),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }

  String _fmtDate(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}
```

---

## 6. Reports Screen

### lib/presentation/screens/reports/reports_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../blocs/reports/reports_bloc.dart';
import '../../../data/repositories/reports_repository.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsBloc()..add(const ReportsLoadRequested()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Отчёты'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: BlocBuilder<ReportsBloc, ReportsState>(
          builder: (context, state) {
            if (state is ReportsLoading || state is ReportsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ReportsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Ошибка: ${state.message}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<ReportsBloc>().add(const ReportsLoadRequested()),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            }
            if (state is ReportsLoaded) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Revenue chart
                    const Text('Выручка', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (state.revenue.isEmpty)
                      const Card(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Нет данных'))))
                    else
                      SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: state.revenue.map((r) => r.value).reduce((a, b) => a > b ? a : b) * 1.2,
                            barGroups: state.revenue.asMap().entries.map((e) => BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.value,
                                  color: Colors.orange,
                                  width: 16,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                              ],
                            )).toList(),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, _) => Text(
                                    state.revenue[v.toInt()].label,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                    // Top tools
                    const Text('Топ инструментов', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (state.topTools.isEmpty)
                      const Card(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Нет данных'))))
                    else
                      ...state.topTools.asMap().entries.map((e) {
                        final t = e.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.orange,
                              child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(t.toolName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${t.bookingsCount} бронирований'),
                            trailing: Text(
                              '₸${t.revenue.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
```

---

## 7. Navigation — add Reports tab

In `app.dart` MainScreen:
- Add Reports tab to bottom navigation
- Add `ReportsScreen` import
- Reports icon: `Icons.bar_chart`

```dart
// In MainScreen:
final _screens = const [
  DashboardScreen(),         // was: const DashboardScreen()
  ClientsListScreen(),
  ToolsListScreen(),
  BookingsListScreen(),
  ReportsScreen(),           // NEW tab
];

// Add to NavigationBar:
NavigationDestination(
  icon: Icon(Icons.bar_chart_outlined),
  selectedIcon: Icon(Icons.bar_chart),
  label: 'Отчёты',
),
```

## Files to create/modify

**CREATE:**
```
mobile/rentinhand/lib/data/repositories/dashboard_repository.dart
mobile/rentinhand/lib/data/repositories/reports_repository.dart
mobile/rentinhand/lib/presentation/blocs/dashboard/dashboard_bloc.dart
mobile/rentinhand/lib/presentation/blocs/reports/reports_bloc.dart
mobile/rentinhand/lib/presentation/screens/reports/reports_screen.dart
```

**MODIFY:**
```
mobile/rentinhand/lib/presentation/screens/dashboard/dashboard_screen.dart
mobile/rentinhand/lib/app.dart
```

## Criteria
1. Dashboard shows real data from API (or graceful error if backend not ready)
2. Reports screen shows BarChart with fl_chart
3. Top tools list with revenue
4. All 5 tabs in bottom nav
5. flutter analyze: 0 errors
