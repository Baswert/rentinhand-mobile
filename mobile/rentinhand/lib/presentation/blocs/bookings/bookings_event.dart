import 'package:equatable/equatable.dart';
import '../../../data/models/booking_model.dart';

abstract class BookingsEvent extends Equatable {
  const BookingsEvent();
  @override
  List<Object?> get props => [];
}

class BookingsLoadRequested extends BookingsEvent {}

class BookingCreateRequested extends BookingsEvent {
  final BookingModel booking;
  const BookingCreateRequested(this.booking);
  @override
  List<Object?> get props => [booking];
}

class BookingUpdateRequested extends BookingsEvent {
  final String id;
  final BookingModel booking;
  const BookingUpdateRequested(this.id, this.booking);
  @override
  List<Object?> get props => [id, booking];
}

class BookingDeleteRequested extends BookingsEvent {
  final String id;
  const BookingDeleteRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class BookingStatusUpdateRequested extends BookingsEvent {
  final String id;
  final BookingStatus status;
  const BookingStatusUpdateRequested(this.id, this.status);
  @override
  List<Object?> get props => [id, status];
}
