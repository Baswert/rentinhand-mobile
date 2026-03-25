import '../constants/api_constants.dart';

class Endpoints {
  // Auth
  static String login() => ApiConstants.login;

  // Dashboard
  static String dashboard() => ApiConstants.dashboard;

  // Clients
  static String clients() => ApiConstants.clients;
  static String client(String id) => '${ApiConstants.clients}/$id';
  static String searchClients() => '${ApiConstants.clients}/search';

  // Tools
  static String tools() => ApiConstants.tools;
  static String tool(String id) => '${ApiConstants.tools}/$id';
  static String availableTools() => '${ApiConstants.tools}/available';

  // Bookings
  static String bookings() => ApiConstants.bookings;
  static String booking(String id) => '${ApiConstants.bookings}/$id';

  // Voice AI
  static String voiceTranscribe() => ApiConstants.voiceTranscribe;
  static String voiceFillBooking() => ApiConstants.voiceFillBooking;
}
