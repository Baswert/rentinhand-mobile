import 'package:equatable/equatable.dart';

class ClientModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? company;
  final String? notes;
  final DateTime createdAt;

  const ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.company,
    this.notes,
    required this.createdAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) => ClientModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    phone: json['phone'] ?? '',
    email: json['email'],
    company: json['company'],
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'name': name,
    'phone': phone,
    if (email != null) 'email': email,
    if (company != null) 'company': company,
    if (notes != null) 'notes': notes,
  };

  ClientModel copyWith({
    String? id, String? name, String? phone, String? email,
    String? company, String? notes, DateTime? createdAt,
  }) => ClientModel(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    company: company ?? this.company,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => [id, name, phone, email, company, notes, createdAt];
}