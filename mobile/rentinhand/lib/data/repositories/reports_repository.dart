import '../../core/network/api_client.dart';

class RevenueData {
  final String label;
  final double value;
  const RevenueData(this.label, this.value);
}

class ToolPopularity {
  final String toolName;
  final int bookingsCount;
  final double revenue;
  const ToolPopularity({
    required this.toolName,
    required this.bookingsCount,
    required this.revenue,
  });
}

class ReportsRepository {
  final ApiClient _api = ApiClient();

  Future<List<RevenueData>> getRevenueChart({String period = 'month'}) async {
    final resp = await _api.dio.get(
      '/v2/reports/revenue',
      queryParameters: {'period': period},
    );
    return (resp.data as List)
        .map((j) => RevenueData(
              j['label'] ?? '',
              (j['value'] ?? 0).toDouble(),
            ))
        .toList();
  }

  Future<List<ToolPopularity>> getTopTools({int limit = 5}) async {
    final resp = await _api.dio.get(
      '/v2/reports/top-tools',
      queryParameters: {'limit': limit},
    );
    return (resp.data as List)
        .map((j) => ToolPopularity(
              toolName: j['toolName'] ?? '',
              bookingsCount: j['bookingsCount'] ?? 0,
              revenue: (j['revenue'] ?? 0).toDouble(),
            ))
        .toList();
  }
}
