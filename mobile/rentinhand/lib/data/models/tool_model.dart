import 'package:equatable/equatable.dart';

enum ToolStatus { available, rented, maintenance }

class ToolModel extends Equatable {
  final String id;
  final String name;
  final String category;
  final double pricePerDay;
  final double? pricePerWeek;
  final String? description;
  final String? imageUrl;
  final ToolStatus status;
  final String? qrCode;

  const ToolModel({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerDay,
    this.pricePerWeek,
    this.description,
    this.imageUrl,
    this.status = ToolStatus.available,
    this.qrCode,
  });

  factory ToolModel.fromJson(Map<String, dynamic> json) => ToolModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    category: json['category'] ?? '',
    pricePerDay: (json['pricePerDay'] ?? json['price_per_day'] ?? 0).toDouble(),
    pricePerWeek: (json['pricePerWeek'] ?? json['price_per_week'])?.toDouble(),
    description: json['description'],
    imageUrl: json['imageUrl'] ?? json['image_url'],
    status: ToolStatus.values.firstWhere(
      (s) => s.name == (json['status'] ?? 'available'),
      orElse: () => ToolStatus.available,
    ),
    qrCode: json['qrCode'] ?? json['qr_code'],
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'name': name,
    'category': category,
    'pricePerDay': pricePerDay,
    if (pricePerWeek != null) 'pricePerWeek': pricePerWeek,
    if (description != null) 'description': description,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'status': status.name,
  };

  ToolModel copyWith({
    String? id, String? name, String? category, double? pricePerDay,
    double? pricePerWeek, String? description, String? imageUrl,
    ToolStatus? status, String? qrCode,
  }) => ToolModel(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    pricePerDay: pricePerDay ?? this.pricePerDay,
    pricePerWeek: pricePerWeek ?? this.pricePerWeek,
    description: description ?? this.description,
    imageUrl: imageUrl ?? this.imageUrl,
    status: status ?? this.status,
    qrCode: qrCode ?? this.qrCode,
  );

  String get statusLabel {
    switch (status) {
      case ToolStatus.available: return 'Доступен';
      case ToolStatus.rented: return 'В аренде';
      case ToolStatus.maintenance: return 'На обслуживании';
    }
  }

  @override
  List<Object?> get props => [id, name, category, pricePerDay, pricePerWeek, description, imageUrl, status, qrCode];
}