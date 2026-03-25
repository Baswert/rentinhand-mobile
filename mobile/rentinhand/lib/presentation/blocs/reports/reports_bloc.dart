import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/reports_repository.dart';

// Events
abstract class ReportsEvent extends Equatable {
  const ReportsEvent();
  @override
  List<Object?> get props => [];
}

class ReportsLoadRequested extends ReportsEvent {
  final String period;
  const ReportsLoadRequested({this.period = 'month'});
  @override
  List<Object?> get props => [period];
}

// States
abstract class ReportsState extends Equatable {
  const ReportsState();
  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final List<RevenueData> revenue;
  final List<ToolPopularity> topTools;
  const ReportsLoaded({required this.revenue, required this.topTools});
  @override
  List<Object?> get props => [revenue, topTools];
}

class ReportsError extends ReportsState {
  final String message;
  const ReportsError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportsRepository _repository;

  ReportsBloc({ReportsRepository? repository})
      : _repository = repository ?? ReportsRepository(),
        super(ReportsInitial()) {
    on<ReportsLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(ReportsLoadRequested event, Emitter<ReportsState> emit) async {
    emit(ReportsLoading());
    try {
      final revenue = await _repository.getRevenueChart(period: event.period);
      final topTools = await _repository.getTopTools();
      emit(ReportsLoaded(revenue: revenue, topTools: topTools));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }
}
