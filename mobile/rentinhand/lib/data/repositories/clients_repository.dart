import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/client_model.dart';

class ClientsRepository {
  final ApiClient _api = ApiClient();

  Future<List<ClientModel>> getClients() async {
    final resp = await _api.dio.get(ApiConstants.clients);
    return (resp.data as List).map((j) => ClientModel.fromJson(j)).toList();
  }

  Future<ClientModel> getClient(String id) async {
    final resp = await _api.dio.get('${ApiConstants.clients}/$id');
    return ClientModel.fromJson(resp.data);
  }

  Future<ClientModel> createClient(ClientModel client) async {
    final resp = await _api.dio.post(
      ApiConstants.clients,
      data: client.toJson()..remove('id'),
    );
    return ClientModel.fromJson(resp.data);
  }

  Future<ClientModel> updateClient(String id, ClientModel client) async {
    final resp = await _api.dio.put(
      '${ApiConstants.clients}/$id',
      data: client.toJson()..remove('id'),
    );
    return ClientModel.fromJson(resp.data);
  }

  Future<void> deleteClient(String id) async {
    await _api.dio.delete('${ApiConstants.clients}/$id');
  }

  Future<List<ClientModel>> searchClients(String query) async {
    final resp = await _api.dio.get(
      '${ApiConstants.clients}/search',
      queryParameters: {'q': query},
    );
    return (resp.data as List).map((j) => ClientModel.fromJson(j)).toList();
  }
}