import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/tool_model.dart';

class ToolsRepository {
  final ApiClient _api = ApiClient();

  Future<List<ToolModel>> getTools() async {
    final resp = await _api.dio.get(ApiConstants.tools);
    return (resp.data as List).map((j) => ToolModel.fromJson(j)).toList();
  }

  Future<ToolModel> getTool(String id) async {
    final resp = await _api.dio.get('${ApiConstants.tools}/$id');
    return ToolModel.fromJson(resp.data);
  }

  Future<ToolModel> createTool(ToolModel tool) async {
    final resp = await _api.dio.post(
      ApiConstants.tools,
      data: tool.toJson()..remove('id'),
    );
    return ToolModel.fromJson(resp.data);
  }

  Future<ToolModel> updateTool(String id, ToolModel tool) async {
    final resp = await _api.dio.put(
      '${ApiConstants.tools}/$id',
      data: tool.toJson()..remove('id'),
    );
    return ToolModel.fromJson(resp.data);
  }

  Future<void> deleteTool(String id) async {
    await _api.dio.delete('${ApiConstants.tools}/$id');
  }

  Future<List<ToolModel>> getAvailableTools({DateTime? date}) async {
    final params = date != null ? {'date': date.toIso8601String()} : null;
    final resp = await _api.dio.get(
      '${ApiConstants.tools}/available',
      queryParameters: params,
    );
    return (resp.data as List).map((j) => ToolModel.fromJson(j)).toList();
  }
}