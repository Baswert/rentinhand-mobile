import 'package:equatable/equatable.dart';
import '../../../data/models/client_model.dart';

abstract class ClientsEvent extends Equatable {
  const ClientsEvent();
  @override
  List<Object?> get props => [];
}

class ClientsLoadRequested extends ClientsEvent {}

class ClientCreateRequested extends ClientsEvent {
  final ClientModel client;
  const ClientCreateRequested(this.client);
  @override
  List<Object?> get props => [client];
}

class ClientUpdateRequested extends ClientsEvent {
  final String id;
  final ClientModel client;
  const ClientUpdateRequested(this.id, this.client);
  @override
  List<Object?> get props => [id, client];
}

class ClientDeleteRequested extends ClientsEvent {
  final String id;
  const ClientDeleteRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class ClientSearchRequested extends ClientsEvent {
  final String query;
  const ClientSearchRequested(this.query);
  @override
  List<Object?> get props => [query];
}
