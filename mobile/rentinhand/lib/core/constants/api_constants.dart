class ApiConstants {
  static const String baseUrl = 'http://localhost:3000/api';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Auth
  static const String login = '/auth/login';

  // Mobile
  static const String dashboard = '/v2/mobile/dashboard';

  // Core entities
  static const String clients = '/clients';
  static const String tools = '/tools';
  static const String bookings = '/bookings';

  // Voice AI
  static const String voiceTranscribe = '/v2/voice/transcribe';
  static const String voiceFillBooking = '/v2/voice/fill-booking';
}
