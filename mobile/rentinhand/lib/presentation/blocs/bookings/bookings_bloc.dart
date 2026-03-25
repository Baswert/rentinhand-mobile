import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/bookings_repository.dart';
import 'bookings_event.dart';
import 'bookings_state.dart';

class BookingsBloc extends Bloc<BookingsEvent, BookingsState> {
  final BookingsRepository _repository;

  BookingsBloc({BookingsRepository? repository})
      : _repository = repository ?? BookingsRepository(),
        super(BookingsInitial()) {
    on<BookingsLoadRequested>(_onLoad);
    on<BookingCreateRequested>(_onCreate);
    on<BookingUpdateRequested>(_onUpdate);
    on<BookingDeleteRequested>(_onDelete);
    on<BookingStatusUpdateRequested>(_onStatusUpdate);
  }

  Future<void> _onLoad(BookingsLoadRequested event, Emitter<BookingsState> emit) async {
    emit(BookingsLoading());
    try {
      final bookings = await _repository.getBookings();
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }

  Future<void> _onCreate(BookingCreateRequested event, Emitter<BookingsState> emit) async {
    emit(BookingsLoading());
    try {
      await _repository.createBooking(event.booking);
      final bookings = await _repository.getBookings();
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }

  Future<void> _onUpdate(BookingUpdateRequested event, Emitter<BookingsState> emit) async {
    emit(BookingsLoading());
    try {
      await _repository.updateBooking(event.id, event.booking);
      final bookings = await _repository.getBookings();
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }

  Future<void> _onDelete(BookingDeleteRequested event, Emitter<BookingsState> emit) async {
    emit(BookingsLoading());
    try {
      await _repository.deleteBooking(event.id);
      final bookings = await _repository.getBookings();
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }

  Future<void> _onStatusUpdate(BookingStatusUpdateRequested event, Emitter<BookingsState> emit) async {
    emit(BookingsLoading());
    try {
      await _repository.updateStatus(event.id, event.status);
      final bookings = await _repository.getBookings();
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }
}
