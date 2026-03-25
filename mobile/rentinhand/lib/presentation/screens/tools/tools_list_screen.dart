import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/tools/tools_bloc.dart';
import '../../blocs/tools/tools_event.dart';
import '../../blocs/tools/tools_state.dart';
import '../../../data/models/tool_model.dart';
import 'tool_detail_screen.dart';
import 'tool_form_screen.dart';

class ToolsListScreen extends StatefulWidget {
  const ToolsListScreen({super.key});
  @override
  State<ToolsListScreen> createState() => _ToolsListScreenState();
}

class _ToolsListScreenState extends State<ToolsListScreen> {
  ToolStatus? _filter;

  @override
  void initState() {
    super.initState();
    context.read<ToolsBloc>().add(ToolsLoadRequested());
  }

  List<ToolModel> _filterTools(List<ToolModel> tools) {
    if (_filter == null) return tools;
    return tools.where((t) => t.status == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Инструменты'),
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
                FilterChip(
                  label: const Text('Все'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                  selectedColor: Colors.orange[200],
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Доступен'),
                  selected: _filter == ToolStatus.available,
                  onSelected: (_) => setState(() => _filter = ToolStatus.available),
                  selectedColor: Colors.green[200],
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('В аренде'),
                  selected: _filter == ToolStatus.rented,
                  onSelected: (_) => setState(() => _filter = ToolStatus.rented),
                  selectedColor: Colors.blue[200],
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('На обслуживании'),
                  selected: _filter == ToolStatus.maintenance,
                  onSelected: (_) => setState(() => _filter = ToolStatus.maintenance),
                  selectedColor: Colors.orange[200],
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ToolsBloc, ToolsState>(
              builder: (context, state) {
                if (state is ToolsLoading) return const Center(child: CircularProgressIndicator());
                if (state is ToolsError) return Center(child: Text('Ошибка: ${state.message}'));
                if (state is ToolsLoaded) {
                  final tools = _filterTools(state.tools);
                  if (tools.isEmpty) return const Center(child: Text('Нет инструментов'));
                  return RefreshIndicator(
                    onRefresh: () async => context.read<ToolsBloc>().add(ToolsLoadRequested()),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, childAspectRatio: 0.8,
                        crossAxisSpacing: 8, mainAxisSpacing: 8,
                      ),
                      itemCount: tools.length,
                      itemBuilder: (context, index) {
                        final tool = tools[index];
                        return Card(
                          child: InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: context.read<ToolsBloc>(),
                                  child: ToolDetailScreen(tool: tool),
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 60, width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.orange[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(Icons.build, size: 32, color: Colors.orange[700]),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(tool.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(tool.category,
                                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('₸${tool.pricePerDay.toStringAsFixed(0)}/день',
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: tool.status == ToolStatus.available
                                              ? Colors.green[100]
                                              : tool.status == ToolStatus.rented
                                                  ? Colors.blue[100] : Colors.orange[100],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(tool.statusLabel,
                                          style: TextStyle(fontSize: 10, color: Colors.grey[700])),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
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
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<ToolsBloc>(),
              child: const ToolFormScreen(),
            ),
          ),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
