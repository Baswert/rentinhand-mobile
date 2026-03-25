import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/tool_model.dart';
import '../../blocs/tools/tools_bloc.dart';
import '../../blocs/tools/tools_event.dart';
import 'tool_form_screen.dart';

class ToolDetailScreen extends StatelessWidget {
  final ToolModel tool;
  const ToolDetailScreen({super.key, required this.tool});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Инструмент'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) =>
                BlocProvider.value(value: context.read<ToolsBloc>(),
                  child: ToolFormScreen(tool: tool)))),
          ),
          IconButton(icon: const Icon(Icons.delete), onPressed: () => _confirmDelete(context)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200, width: double.infinity,
              decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.build, size: 80, color: Colors.orange[700]),
            ),
            const SizedBox(height: 16),
            Text(tool.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Chip(
              label: Text(tool.statusLabel, style: const TextStyle(color: Colors.white)),
              backgroundColor: tool.status == ToolStatus.available
                  ? Colors.green : tool.status == ToolStatus.rented ? Colors.blue : Colors.orange,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('Категория', tool.category),
                    _row('Цена/день', '₸${tool.pricePerDay.toStringAsFixed(0)}'),
                    if (tool.pricePerWeek != null) _row('Цена/неделя', '₸${tool.pricePerWeek!.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            if (tool.description != null && tool.description!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Описание', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(tool.description!))),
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить инструмент?'),
        content: Text('Вы уверены что хотите удалить "${tool.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              context.read<ToolsBloc>().add(ToolDeleteRequested(tool.id));
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
