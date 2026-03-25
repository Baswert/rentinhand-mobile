import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/booking_model.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/tool_model.dart';
import '../../../data/models/voice_result_model.dart';
import '../../blocs/bookings/bookings_bloc.dart';
import '../../blocs/bookings/bookings_event.dart';
import '../../blocs/bookings/bookings_state.dart';
import '../../blocs/clients/clients_bloc.dart';
import '../../blocs/clients/clients_state.dart';
import '../../blocs/tools/tools_bloc.dart';
import '../../blocs/tools/tools_state.dart';

class BookingFormScreen extends StatefulWidget {
  final BookingModel? booking;
  final VoiceResultModel? voiceResult;
  const BookingFormScreen({super.key, this.booking, this.voiceResult});
  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedClientId;
  String? _selectedToolId;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  bool get _isEditing => widget.booking != null;

  @override
  void initState() {
    super.initState();
    if (widget.booking != null) {
      _selectedClientId = widget.booking!.clientId;
      _selectedToolId = widget.booking!.toolId;
      _startDate = widget.booking!.startDate;
      _endDate = widget.booking!.endDate;
      _priceController.text = widget.booking!.totalPrice?.toString() ?? '';
      _notesController.text = widget.booking!.notes ?? '';
    } else if (widget.voiceResult != null) {
      // Pre-fill from Voice AI result
      if (widget.voiceResult!.startDate != null) {
        final parsed = DateTime.tryParse(widget.voiceResult!.startDate!);
        if (parsed != null) _startDate = parsed;
      }
      if (widget.voiceResult!.endDate != null) {
        _endDate = DateTime.tryParse(widget.voiceResult!.endDate!);
      }
      if (widget.voiceResult!.totalPrice != null) {
        _priceController.text = widget.voiceResult!.totalPrice!.toString();
      }
      if (widget.voiceResult!.notes != null) {
        _notesController.text = widget.voiceResult!.notes!;
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final initial = isStart ? _startDate : (_endDate ?? _startDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate)) _endDate = null;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedClientId == null || _selectedToolId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите клиента и инструмент'), backgroundColor: Colors.red),
      );
      return;
    }
    final booking = BookingModel(
      id: widget.booking?.id ?? '',
      clientId: _selectedClientId!,
      toolId: _selectedToolId!,
      startDate: _startDate,
      endDate: _endDate,
      totalPrice: _priceController.text.trim().isEmpty ? null : double.tryParse(_priceController.text),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.booking?.createdAt ?? DateTime.now(),
      status: widget.booking?.status ?? BookingStatus.draft,
    );
    if (_isEditing) {
      context.read<BookingsBloc>().add(BookingUpdateRequested(widget.booking!.id, booking));
    } else {
      context.read<BookingsBloc>().add(BookingCreateRequested(booking));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редактировать' : 'Новое бронирование'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: BlocListener<BookingsBloc, BookingsState>(
        listener: (context, state) {
          if (state is BookingsLoaded) Navigator.pop(context);
          if (state is BookingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Client dropdown
                const Text('Клиент *', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                BlocBuilder<ClientsBloc, ClientsState>(
                  builder: (context, state) {
                    final clients = state is ClientsLoaded ? state.clients : <ClientModel>[];
                    return DropdownButtonFormField<String>(
                      value: _selectedClientId,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.person)),
                      hint: const Text('Выберите клиента'),
                      items: clients.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                      onChanged: (v) => setState(() => _selectedClientId = v),
                      validator: (v) => v == null ? 'Выберите клиента' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Tool dropdown
                const Text('Инструмент *', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                BlocBuilder<ToolsBloc, ToolsState>(
                  builder: (context, state) {
                    final tools = state is ToolsLoaded ? state.tools : <ToolModel>[];
                    return DropdownButtonFormField<String>(
                      value: _selectedToolId,
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.build)),
                      hint: const Text('Выберите инструмент'),
                      items: tools.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
                      onChanged: (v) => setState(() => _selectedToolId = v),
                      validator: (v) => v == null ? 'Выберите инструмент' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Dates
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Дата начала *', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _pickDate(context, true),
                            child: InputDecorator(
                              decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today)),
                              child: Text(_fmt(_startDate)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Дата окончания', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _pickDate(context, false),
                            child: InputDecorator(
                              decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today)),
                              child: Text(_endDate != null ? _fmt(_endDate!) : 'Не выбрано'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Price
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: 'Сумма (₸)',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                // Notes
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Заметки',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                BlocBuilder<BookingsBloc, BookingsState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state is BookingsLoading ? null : _save,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                        child: state is BookingsLoading
                            ? const SizedBox(height: 20, width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(_isEditing ? 'Сохранить' : 'Создать',
                                style: const TextStyle(fontSize: 16)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}
