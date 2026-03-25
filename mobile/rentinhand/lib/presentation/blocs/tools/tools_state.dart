import 'package:equatable/equatable.dart';
import '../../../data/models/tool_model.dart';

abstract class ToolsState extends Equatable {
  const ToolsState();
  @override
  List<Object?> get props => [];
}

class ToolsInitial extends ToolsState {}

class ToolsLoading extends ToolsState {}

class ToolsLoaded extends ToolsState {
  final List<ToolModel> tools;
  const ToolsLoaded(this.tools);
  @override
  List<Object?> get props => [tools];
}

class ToolsError extends ToolsState {
  final String message;
  const ToolsError(this.message);
  @override
  List<Object?> get props => [message];
}
