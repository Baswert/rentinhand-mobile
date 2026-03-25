import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/clients_repository.dart';
import 'clients_event.dart';
import 'clients_state.dart';

class ClientsBloc extends Bloc<ClientsEvent, ClientsState> {
  final ClientsRepository _repository;

  ClientsBloc({ClientsRepository? repository})
      : _repository = repository ?? ClientsRepository(),
        super(ClientsInitial()) {
    on<ClientsLoadRequested>(_onLoad);
    on<ClientCreateRequested>(_onCreate);
    on<ClientUpdateRequested>(_onUpdate);
    on<ClientDeleteRequested>(_onDelete);
    on<ClientSearchRequested>(_onSearch);
  }

  Future<void> _onLoad(ClientsLoadRequested event, Emitter<ClientsState> emit) async {
    emit(ClientsLoading());
    try {
      final clients = await _repository.getClients();
      emit(ClientsLoaded(clients));
    } catch (e) {
      emit(ClientsError(e.toString()));
    }
  }

  Future<void> _onCreate(ClientCreateRequested event, Emitter<ClientsState> emit) async {
    emit(ClientsLoading());
    try {
      await _repository.createClient(event.client);
      final clients = await _repository.getClients();
      emit(ClientsLoaded(clients));
    } catch (e) {
      emit(ClientsError(e.toString()));
    }
  }

  Future<void> _onUpdate(ClientUpdateRequested event, Emitter<ClientsState> emit) async {
    emit(ClientsLoading());
    try {
      await _repository.updateClient(event.id, event.client);
      final clients = await _repository.getClients();
      emit(ClientsLoaded(clients));
    } catch (e) {
      emit(ClientsError(e.toString()));
    }
  }

  Future<void> _onDelete(ClientDeleteRequested event, Emitter<ClientsState> emit) async {
    emit(ClientsLoading());
    try {
      await _repository.deleteClient(event.id);
      final clients = await _repository.getClients();
      emit(ClientsLoaded(clients));
    } catch (e) {
      emit(ClientsError(e.toString()));
    }
  }

  Future<void> _onSearch(ClientSearchRequested event, Emitter<ClientsState> emit) async {
    emit(ClientsLoading());
    try {
      final clients = event.query.isEmpty
          ? await _repository.getClients()
          : await _repository.searchClients(event.query);
      emit(ClientsLoaded(clients));
    } catch (e) {
      emit(ClientsError(e.toString()));
    }
  }
}
