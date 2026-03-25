import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/tool_model.dart';
import '../../blocs/tools/tools_bloc.dart';
import '../../blocs/tools/tools_event.dart';
import '../../blocs/tools/tools_state.dart';

class ToolFormScreen extends StatefulWidget {
  final ToolModel? tool;
  const ToolFormScreen({super.key, this.tool});
  @override
  State<ToolFormScreen> createState() => _ToolFormScreenState();
}

class _ToolFormScreenState extends State<ToolFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _priceDayController;
  late final TextEditingController _priceWeekController;
  late final TextEditingController _descController;

  bool get _isEditing => widget.tool != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tool?.name ?? '');
    _categoryController = TextEditingController(text: widget.tool?.category ?? '');
    _priceDayController = TextEditingController(text: widget.tool?.pricePerDay.toString() ?? '');
    _priceWeekController = TextEditingController(text: widget.tool?.pricePerWeek?.toString() ?? '');
    _descController = TextEditingController(text: widget.tool?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _priceDayController.dispose();
    _priceWeekController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tool = ToolModel(
      id: widget.tool?.id ?? '',
      name: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      pricePerDay: double.tryParse(_priceDayController.text) ?? 0,
      pricePerWeek: _priceWeekController.text.trim().isEmpty ? null : double.tryParse(_priceWeekController.text),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
      status: widget.tool?.status ?? ToolStatus.available,
    );
    if (_isEditing) {
      context.read<ToolsBloc>().add(ToolUpdateRequested(widget.tool!.id, tool));
    } else {
      context.read<ToolsBloc>().add(ToolCreateRequested(tool));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редактировать' : 'Новый инструмент'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: BlocListener<ToolsBloc, ToolsState>(
        listener: (context, state) {
          if (state is ToolsLoaded) Navigator.pop(context);
          if (state is ToolsError) {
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
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Название *', prefixIcon: Icon(Icons.build)),
                  validator: (v) => v?.trim().isEmpty ?? true ? 'Обязательно' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(labelText: 'Категория *', prefixIcon: Icon(Icons.category)),
                  validator: (v) => v?.trim().isEmpty ?? true ? 'Обязательно' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceDayController,
                  decoration: const InputDecoration(labelText: 'Цена/день *', prefixIcon: Icon(Icons.attach_money)),
                  keyboardType: TextInputType.number,
                  validator: (v) => v?.trim().isEmpty ?? true ? 'Обязательно' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceWeekController,
                  decoration: const InputDecoration(labelText: 'Цена/неделя', prefixIcon: Icon(Icons.attach_money)),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Описание', prefixIcon: Icon(Icons.description)),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                BlocBuilder<ToolsBloc, ToolsState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state is ToolsLoading ? null : _save,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                        child: state is ToolsLoading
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
}
