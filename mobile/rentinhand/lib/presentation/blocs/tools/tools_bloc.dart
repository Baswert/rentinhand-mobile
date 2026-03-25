import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/tools_repository.dart';
import 'tools_event.dart';
import 'tools_state.dart';

class ToolsBloc extends Bloc<ToolsEvent, ToolsState> {
  final ToolsRepository _repository;

  ToolsBloc({ToolsRepository? repository})
      : _repository = repository ?? ToolsRepository(),
        super(ToolsInitial()) {
    on<ToolsLoadRequested>(_onLoad);
    on<ToolCreateRequested>(_onCreate);
    on<ToolUpdateRequested>(_onUpdate);
    on<ToolDeleteRequested>(_onDelete);
  }

  Future<void> _onLoad(ToolsLoadRequested event, Emitter<ToolsState> emit) async {
    emit(ToolsLoading());
    try {
      final tools = await _repository.getTools();
      emit(ToolsLoaded(tools));
    } catch (e) {
      emit(ToolsError(e.toString()));
    }
  }

  Future<void> _onCreate(ToolCreateRequested event, Emitter<ToolsState> emit) async {
    emit(ToolsLoading());
    try {
      await _repository.createTool(event.tool);
      final tools = await _repository.getTools();
      emit(ToolsLoaded(tools));
    } catch (e) {
      emit(ToolsError(e.toString()));
    }
  }

  Future<void> _onUpdate(ToolUpdateRequested event, Emitter<ToolsState> emit) async {
    emit(ToolsLoading());
    try {
      await _repository.updateTool(event.id, event.tool);
      final tools = await _repository.getTools();
      emit(ToolsLoaded(tools));
    } catch (e) {
      emit(ToolsError(e.toString()));
    }
  }

  Future<void> _onDelete(ToolDeleteRequested event, Emitter<ToolsState> emit) async {
    emit(ToolsLoading());
    try {
      await _repository.deleteTool(event.id);
      final tools = await _repository.getTools();
      emit(ToolsLoaded(tools));
    } catch (e) {
      emit(ToolsError(e.toString()));
    }
  }
}
