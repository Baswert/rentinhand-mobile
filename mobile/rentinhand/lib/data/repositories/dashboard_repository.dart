import '../../core/network/api_client.dart';
import '../models/booking_model.dart';

class DashboardModel {
  final int activeBookings;
  final int totalClients;
  final int totalTools;
  final int availableTools;
  final double monthRevenue;
  final List<BookingModel> recentBookings;

  const DashboardModel({
    required this.activeBookings,
    required this.totalClients,
    required this.totalTools,
    required this.availableTools,
    required this.monthRevenue,
    required this.recentBookings,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      activeBookings: json['activeBookings'] ?? 0,
      totalClients: json['totalClients'] ?? 0,
      totalTools: json['totalTools'] ?? 0,
      availableTools: json['availableTools'] ?? 0,
      monthRevenue: (json['monthRevenue'] ?? 0).toDouble(),
      recentBookings: (json['recentBookings'] as List?)
              ?.map((j) => BookingModel.fromJson(j))
              .toList() ??
          [],
    );
  }
}

class DashboardRepository {
  final ApiClient _api = ApiClient();

  Future<DashboardModel> getDashboard() async {
    final resp = await _api.dio.get('/v2/mobile/dashboard');
    return DashboardModel.fromJson(resp.data as Map<String, dynamic>);
  }
}
