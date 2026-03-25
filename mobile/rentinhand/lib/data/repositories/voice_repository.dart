import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/voice_result_model.dart';

class VoiceRepository {
  final ApiClient _api = ApiClient();

  Future<VoiceResultModel> extractBooking(String text) async {
    try {
      final resp = await _api.dio.post(
        ApiConstants.voiceFillBooking,
        data: {'text': text},
      );
      if (resp.data['success'] == true) {
        return VoiceResultModel.fromJson(resp.data as Map<String, dynamic>);
      } else {
        throw Exception(resp.data['error'] ?? 'Unknown error');
      }
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['error'] ??
        e.message ??
        'Network error',
      );
    }
  }
}
