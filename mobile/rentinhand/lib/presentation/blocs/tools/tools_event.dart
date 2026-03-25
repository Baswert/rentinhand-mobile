import 'package:equatable/equatable.dart';
import '../../../data/models/tool_model.dart';

abstract class ToolsEvent extends Equatable {
  const ToolsEvent();
  @override
  List<Object?> get props => [];
}

class ToolsLoadRequested extends ToolsEvent {}

class ToolCreateRequested extends ToolsEvent {
  final ToolModel tool;
  const ToolCreateRequested(this.tool);
  @override
  List<Object?> get props => [tool];
}

class ToolUpdateRequested extends ToolsEvent {
  final String id;
  final ToolModel tool;
  const ToolUpdateRequested(this.id, this.tool);
  @override
  List<Object?> get props => [id, tool];
}

class ToolDeleteRequested extends ToolsEvent {
  final String id;
  const ToolDeleteRequested(this.id);
  @override
  List<Object?> get props => [id];
}
