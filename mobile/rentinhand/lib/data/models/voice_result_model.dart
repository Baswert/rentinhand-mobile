import 'package:equatable/equatable.dart';

class VoiceResultModel extends Equatable {
  final String? clientName;
  final String? clientPhone;
  final String? toolName;
  final String? startDate;
  final String? endDate;
  final int? durationDays;
  final double? totalPrice;
  final String? notes;
  final double confidence;
  final String rawText;

  const VoiceResultModel({
    this.clientName,
    this.clientPhone,
    this.toolName,
    this.startDate,
    this.endDate,
    this.durationDays,
    this.totalPrice,
    this.notes,
    required this.confidence,
    required this.rawText,
  });

  factory VoiceResultModel.fromJson(Map<String, dynamic> json) {
    // Backend returns: { success, result: {...}, raw_text }
    // or flat: { client_name, tool_name, ... }
    final result = json['result'] as Map<String, dynamic>? ?? json;
    return VoiceResultModel(
      clientName: result['client_name'] ?? result['clientName'],
      clientPhone: result['client_phone'] ?? result['clientPhone'],
      toolName: result['tool_name'] ?? result['toolName'],
      startDate: result['start_date'] ?? result['startDate'],
      endDate: result['end_date'] ?? result['endDate'],
      durationDays: result['duration_days'] ?? result['durationDays'],
      totalPrice: (result['total_price'] ?? result['totalPrice'])?.toDouble(),
      notes: result['notes'],
      confidence: (result['confidence'] ?? 0).toDouble(),
      rawText: json['raw_text'] ?? '',
    );
  }

  bool get hasData =>
      clientName != null || toolName != null || startDate != null;

  String get summary {
    final parts = <String>[];
    if (clientName != null) parts.add('Клиент: $clientName');
    if (toolName != null) parts.add('Инструмент: $toolName');
    if (startDate != null) parts.add('Дата: $startDate');
    if (durationDays != null) parts.add('Дней: $durationDays');
    return parts.isEmpty ? 'Ничего не распознано' : parts.join('\n');
  }

  @override
  List<Object?> get props =>
      [clientName, toolName, startDate, confidence, rawText];
}
