import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum BookingStatus { draft, confirmed, inProgress, completed, cancelled }

class BookingModel extends Equatable {
  final String id;
  final String clientId;
  final String toolId;
  final String? clientName;
  final String? toolName;
  final DateTime startDate;
  final DateTime? endDate;
  final double? totalPrice;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.clientId,
    required this.toolId,
    this.clientName,
    this.toolName,
    required this.startDate,
    this.endDate,
    this.totalPrice,
    this.status = BookingStatus.draft,
    this.notes,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
    id: json['id'] ?? '',
    clientId: json['clientId'] ?? json['client_id'] ?? '',
    toolId: json['toolId'] ?? json['tool_id'] ?? '',
    clientName: json['clientName'] ?? json['client_name'],
    toolName: json['toolName'] ?? json['tool_name'],
    startDate: DateTime.parse(json['startDate'] ?? json['start_date'] ?? DateTime.now().toIso8601String()),
    endDate: json['endDate'] != null || json['end_date'] != null
        ? DateTime.parse(json['endDate'] ?? json['end_date'])
        : null,
    totalPrice: (json['totalPrice'] ?? json['total_price'])?.toDouble(),
    status: BookingStatus.values.firstWhere(
      (s) => s.name == (json['status'] ?? 'draft'),
      orElse: () => BookingStatus.draft,
    ),
    notes: json['notes'],
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'clientId': clientId,
    'toolId': toolId,
    'startDate': startDate.toIso8601String(),
    if (endDate != null) 'endDate': endDate!.toIso8601String(),
    if (totalPrice != null) 'totalPrice': totalPrice,
    if (notes != null) 'notes': notes,
    'status': status.name,
  };

  BookingModel copyWith({
    String? id, String? clientId, String? toolId, String? clientName,
    String? toolName, DateTime? startDate, DateTime? endDate,
    double? totalPrice, BookingStatus? status, String? notes, DateTime? createdAt,
  }) => BookingModel(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    toolId: toolId ?? this.toolId,
    clientName: clientName ?? this.clientName,
    toolName: toolName ?? this.toolName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    totalPrice: totalPrice ?? this.totalPrice,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
  );

  String get statusLabel {
    switch (status) {
      case BookingStatus.draft: return 'Черновик';
      case BookingStatus.confirmed: return 'Подтверждено';
      case BookingStatus.inProgress: return 'В процессе';
      case BookingStatus.completed: return 'Завершено';
      case BookingStatus.cancelled: return 'Отменено';
    }
  }

  Color get statusColor {
    switch (status) {
      case BookingStatus.draft: return Colors.grey;
      case BookingStatus.confirmed: return Colors.blue;
      case BookingStatus.inProgress: return Colors.orange;
      case BookingStatus.completed: return Colors.green;
      case BookingStatus.cancelled: return Colors.red;
    }
  }

  @override
  List<Object?> get props => [id, clientId, toolId, startDate, endDate, totalPrice, status, notes, createdAt];
}