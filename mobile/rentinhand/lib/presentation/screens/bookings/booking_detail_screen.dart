import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/booking_model.dart';
import '../../blocs/bookings/bookings_bloc.dart';
import '../../blocs/bookings/bookings_event.dart';
import 'booking_form_screen.dart';

class BookingDetailScreen extends StatelessWidget {
  final BookingModel booking;
  const BookingDetailScreen({super.key, required this.booking});

  String _fmt(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бронирование'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) =>
              BlocProvider.value(value: context.read<BookingsBloc>(),
                child: BookingFormScreen(booking: booking))))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: booking.statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Chip(
                    label: Text(booking.statusLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    backgroundColor: booking.statusColor,
                  ),
                  const SizedBox(height: 8),
                  if (booking.totalPrice != null)
                    Text('₸${booking.totalPrice!.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  Text('Общая сумма', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Client card
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.person, color: Colors.white)),
                title: Text(booking.clientName ?? booking.clientId, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Клиент'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 8),
            // Tool card
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.build, color: Colors.white)),
                title: Text(booking.toolName ?? booking.toolId, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Инструмент'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
            const SizedBox(height: 16),
            // Dates
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('Дата начала', _fmt(booking.startDate)),
                    if (booking.endDate != null) _row('Дата окончания', _fmt(booking.endDate!)),
                    _row('Создано', _fmt(booking.createdAt)),
                  ],
                ),
              ),
            ),
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Заметки', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(booking.notes!))),
            ],
            const SizedBox(height: 24),
            // Status actions
            if (booking.status != BookingStatus.completed && booking.status != BookingStatus.cancelled) ...[
              const Text('Изменить статус', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (booking.status == BookingStatus.draft)
                    _actionChip(context, 'Подтвердить', Icons.check, Colors.blue, BookingStatus.confirmed),
                  if (booking.status == BookingStatus.confirmed)
                    _actionChip(context, 'В процесс', Icons.play_arrow, Colors.orange, BookingStatus.inProgress),
                  if (booking.status == BookingStatus.inProgress)
                    _actionChip(context, 'Завершить', Icons.done, Colors.green, BookingStatus.completed),
                  _actionChip(context, 'Отменить', Icons.close, Colors.red, BookingStatus.cancelled),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _actionChip(BuildContext ctx, String label, IconData icon, Color color, BookingStatus status) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label),
      onPressed: () {
        ctx.read<BookingsBloc>().add(BookingStatusUpdateRequested(booking.id, status));
        Navigator.pop(ctx);
      },
    );
  }
}
