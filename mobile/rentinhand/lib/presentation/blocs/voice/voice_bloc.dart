import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/voice_repository.dart';
import '../../../data/models/voice_result_model.dart';

// Events
abstract class VoiceEvent extends Equatable {
  const VoiceEvent();
  @override
  List<Object?> get props => [];
}

class VoiceProcessText extends VoiceEvent {
  final String text;
  const VoiceProcessText(this.text);
  @override
  List<Object?> get props => [text];
}

class VoiceReset extends VoiceEvent {}

// States
abstract class VoiceState extends Equatable {
  const VoiceState();
  @override
  List<Object?> get props => [];
}

class VoiceInitial extends VoiceState {}

class VoiceProcessing extends VoiceState {}

class VoiceSuccess extends VoiceState {
  final VoiceResultModel result;
  const VoiceSuccess(this.result);
  @override
  List<Object?> get props => [result];
}

class VoiceError extends VoiceState {
  final String message;
  const VoiceError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class VoiceBloc extends Bloc<VoiceEvent, VoiceState> {
  final VoiceRepository _repository;

  VoiceBloc({VoiceRepository? repository})
      : _repository = repository ?? VoiceRepository(),
        super(VoiceInitial()) {
    on<VoiceProcessText>(_onProcess);
    on<VoiceReset>((_, emit) => emit(VoiceInitial()));
  }

  Future<void> _onProcess(VoiceProcessText event, Emitter<VoiceState> emit) async {
    emit(VoiceProcessing());
    try {
      final result = await _repository.extractBooking(event.text);
      emit(VoiceSuccess(result));
    } catch (e) {
      emit(VoiceError(e.toString()));
    }
  }
}
