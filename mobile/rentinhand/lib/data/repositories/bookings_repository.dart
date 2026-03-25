import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/booking_model.dart';

class BookingsRepository {
  final ApiClient _api = ApiClient();

  Future<List<BookingModel>> getBookings() async {
    final resp = await _api.dio.get(ApiConstants.bookings);
    return (resp.data as List).map((j) => BookingModel.fromJson(j)).toList();
  }

  Future<BookingModel> getBooking(String id) async {
    final resp = await _api.dio.get('${ApiConstants.bookings}/$id');
    return BookingModel.fromJson(resp.data);
  }

  Future<BookingModel> createBooking(BookingModel booking) async {
    final resp = await _api.dio.post(
      ApiConstants.bookings,
      data: booking.toJson()..remove('id'),
    );
    return BookingModel.fromJson(resp.data);
  }

  Future<BookingModel> updateBooking(String id, BookingModel booking) async {
    final resp = await _api.dio.put(
      '${ApiConstants.bookings}/$id',
      data: booking.toJson()..remove('id'),
    );
    return BookingModel.fromJson(resp.data);
  }

  Future<void> deleteBooking(String id) async {
    await _api.dio.delete('${ApiConstants.bookings}/$id');
  }

  Future<BookingModel> updateStatus(String id, BookingStatus status) async {
    final resp = await _api.dio.patch(
      '${ApiConstants.bookings}/$id',
      data: {'status': status.name},
    );
    return BookingModel.fromJson(resp.data);
  }
}