import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/bookings/bookings_bloc.dart';
import '../../blocs/bookings/bookings_event.dart';
import '../../blocs/bookings/bookings_state.dart';
import '../../../data/models/booking_model.dart';
import 'booking_detail_screen.dart';
import 'booking_form_screen.dart';

class BookingsListScreen extends StatefulWidget {
  const BookingsListScreen({super.key});
  @override
  State<BookingsListScreen> createState() => _BookingsListScreenState();
}

class _BookingsListScreenState extends State<BookingsListScreen> {
  BookingStatus? _filter;

  @override
  void initState() {
    super.initState();
    context.read<BookingsBloc>().add(BookingsLoadRequested());
  }

  List<BookingModel> _filterBookings(List<BookingModel> bookings) {
    if (_filter == null) return bookings;
    return bookings.where((b) => b.status == _filter).toList();
  }

  String _fmt(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бронирования'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                FilterChip(label: const Text('Все'), selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null), selectedColor: Colors.orange[200]),
                const SizedBox(width: 8),
                FilterChip(label: const Text('Черновик'), selected: _filter == BookingStatus.draft,
                  onSelected: (_) => setState(() => _filter = BookingStatus.draft), selectedColor: Colors.grey[300]),
                const SizedBox(width: 8),
                FilterChip(label: const Text('Подтверждено'), selected: _filter == BookingStatus.confirmed,
                  onSelected: (_) => setState(() => _filter = BookingStatus.confirmed), selectedColor: Colors.blue[200]),
                const SizedBox(width: 8),
                FilterChip(label: const Text('В процессе'), selected: _filter == BookingStatus.inProgress,
                  onSelected: (_) => setState(() => _filter = BookingStatus.inProgress), selectedColor: Colors.orange[200]),
                const SizedBox(width: 8),
                FilterChip(label: const Text('Завершено'), selected: _filter == BookingStatus.completed,
                  onSelected: (_) => setState(() => _filter = BookingStatus.completed), selectedColor: Colors.green[200]),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<BookingsBloc, BookingsState>(
              builder: (context, state) {
                if (state is BookingsLoading) return const Center(child: CircularProgressIndicator());
                if (state is BookingsError) return Center(child: Text('Ошибка: ${state.message}'));
                if (state is BookingsLoaded) {
                  final bookings = _filterBookings(state.bookings);
                  if (bookings.isEmpty) return const Center(child: Text('Нет бронирований'));
                  return RefreshIndicator(
                    onRefresh: () async => context.read<BookingsBloc>().add(BookingsLoadRequested()),
                    child: ListView.builder(
                      itemCount: bookings.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      itemBuilder: (context, index) {
                        final b = bookings[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: b.statusColor,
                              child: const Icon(Icons.calendar_today, color: Colors.white, size: 20),
                            ),
                            title: Text(b.clientName ?? b.clientId, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.toolName ?? b.toolId),
                                Text(_fmt(b.startDate), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (b.totalPrice != null)
                                  Text('₸${b.totalPrice!.toStringAsFixed(0)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                Chip(
                                  label: Text(b.statusLabel, style: const TextStyle(fontSize: 10, color: Colors.white)),
                                  backgroundColor: b.statusColor,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) =>
                                BlocProvider.value(value: context.read<BookingsBloc>(),
                                  child: BookingDetailScreen(booking: b)))),
                          ),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) =>
            BlocProvider.value(value: context.read<BookingsBloc>(),
              child: const BookingFormScreen()))),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
