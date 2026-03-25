# TZ_FLUTTER_STAGE3 — Voice AI (Backend + Mobile)

**Проект:** `/root/.openclaw/workspace/projects/NEW_CRM_010326`
**Flutter путь:** `/root/.openclaw/workspace/projects/NEW_CRM_010326/mobile/rentinhand/`
**Backend путь:** `/root/.openclaw/workspace/projects/NEW_CRM_010326/backend/`
**Этап:** 3/6 — Voice AI (Backend + Mobile)

---

## Цель

Голосовой AI-помощник: пользователь нажимает 🎤 → говорит "аренда перфоратора Макарову на завтра" → форма бронирования заполняется автоматически.

---

## Part A: Backend — Voice Endpoints

### 1. voice_result_model.ts

Создать: `backend/src/voice/voice-result.model.ts`

```typescript
export interface BookingVoiceResult {
  action: 'create_booking';
  client_name: string | null;
  client_phone: string | null;
  tool_name: string | null;
  start_date: string | null;   // YYYY-MM-DD
  end_date: string | null;
  duration_days: number | null;
  total_price: number | null;
  notes: string | null;
  confidence: number;          // 0.0-1.0
}

export interface ClientVoiceResult {
  action: 'create_client' | 'update_client';
  name: string | null;
  phone: string | null;
  email: string | null;
  company: string | null;
  notes: string | null;
  confidence: number;
}

export interface ToolVoiceResult {
  action: 'create_tool';
  name: string | null;
  category: string | null;
  price_per_day: number | null;
  notes: string | null;
  confidence: number;
}
```

### 2. voice.service.ts — добавить 3 метода

Дополнить существующий `backend/src/voice/voice.service.ts`:

```typescript
// === Нужно ДОБАВИТЬ в voice.service.ts ===

private readonly llmSystemPrompt = `Ты — AI-ассистент для CRM аренды инструментов.
Пользователь присылает голосовое сообщение.
Извлеки из текста параметры бронирования.

Верни ТОЛЬКО JSON (без пояснений, без markdown):
{
  "action": "create_booking",
  "client_name": "имя клиента или null",
  "client_phone": "телефон или null",
  "tool_name": "название инструмента или null",
  "start_date": "YYYY-MM-DD или null",
  "end_date": "YYYY-MM-DD или null",
  "duration_days": число или null,
  "total_price": число или null,
  "notes": "дополнительные заметки или null",
  "confidence": 0.0-1.0
}

Правила:
- Даты парсируй из русских названий ("завтра", "послезавтра", "25 марта")
- Если данных недостаточно — верни null для неизвестных полей
- client_name может быть "новый" — значит клиента нужно создать
- Всегда возвращай валидный JSON`;

async extractBooking(text: string): Promise<BookingVoiceResult> {
  const result = await this.queryLLM(text + '\n\nИзвлеки параметры бронирования.');
  try {
    // Try to extract JSON from response
    const jsonMatch = result.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]) as BookingVoiceResult;
    }
    return JSON.parse(result) as BookingVoiceResult;
  } catch {
    return {
      action: 'create_booking',
      client_name: null,
      client_phone: null,
      tool_name: null,
      start_date: null,
      end_date: null,
      duration_days: null,
      total_price: null,
      notes: null,
      confidence: 0,
    };
  }
}

async extractClient(text: string): Promise<ClientVoiceResult> {
  const prompt = `${text}\n\nИзвлеки параметры клиента. Верни JSON:
{
  "action": "create_client",
  "name": "имя или null",
  "phone": "телефон или null",
  "email": "email или null",
  "company": "компания или null",
  "notes": " заметки или null",
  "confidence": 0.0-1.0
}`;
  const result = await this.queryLLM(prompt);
  try {
    const jsonMatch = result.match(/\{[\s\S]*\}/);
    return JSON.parse(jsonMatch ? jsonMatch[0] : result) as ClientVoiceResult;
  } catch {
    return { action: 'create_client', name: null, phone: null, email: null, company: null, notes: null, confidence: 0 };
  }
}

async extractTool(text: string): Promise<ToolVoiceResult> {
  const prompt = `${text}\n\nИзвлеки параметры инструмента. Верни JSON:
{
  "action": "create_tool",
  "name": "название или null",
  "category": "категория или null",
  "price_per_day": число или null,
  "notes": "заметки или null",
  "confidence": 0.0-1.0
}`;
  const result = await this.queryLLM(prompt);
  try {
    const jsonMatch = result.match(/\{[\s\S]*\}/);
    return JSON.parse(jsonMatch ? jsonMatch[0] : result) as ToolVoiceResult;
  } catch {
    return { action: 'create_tool', name: null, category: null, price_per_day: null, notes: null, confidence: 0 };
  }
}
```

### 3. voice.controller.ts — добавить endpoints

Дополнить `backend/src/voice/voice.controller.ts`:

```typescript
@Post('extract-booking')
@HttpCode(200)
async fillBooking(@Body() body: { text: string }) {
  const text = body.text?.trim();
  if (!text) {
    return { success: false, error: 'text is required' };
  }
  try {
    const result = await this.voiceService.extractBooking(text);
    return {
      success: true,
      result,
      raw_text: text,
    };
  } catch (e) {
    return { success: false, error: (e as Error).message };
  }
}

@Post('extract-client')
@HttpCode(200)
async fillClient(@Body() body: { text: string }) {
  const text = body.text?.trim();
  if (!text) {
    return { success: false, error: 'text is required' };
  }
  try {
    const result = await this.voiceService.extractClient(text);
    return {
      success: true,
      result,
      raw_text: text,
    };
  } catch (e) {
    return { success: false, error: (e as Error).message };
  }
}

@Post('extract-tool')
@HttpCode(200)
async fillTool(@Body() body: { text: string }) {
  const text = body.text?.trim();
  if (!text) {
    return { success: false, error: 'text is required' };
  }
  try {
    const result = await this.voiceService.extractTool(text);
    return {
      success: true,
      result,
      raw_text: text,
    };
  } catch (e) {
    return { success: false, error: (e as Error).message };
  }
}
```

---

## Part B: Mobile — Voice AI

### 4. voice_result_model.dart

`mobile/rentinhand/lib/data/models/voice_result_model.dart`

```dart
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

  factory VoiceResultModel.fromJson(Map<String, dynamic> json) => VoiceResultModel(
    clientName: json['client_name'] ?? json['result']?['client_name'],
    clientPhone: json['client_phone'] ?? json['result']?['client_phone'],
    toolName: json['tool_name'] ?? json['result']?['tool_name'],
    startDate: json['start_date'] ?? json['result']?['start_date'],
    endDate: json['end_date'] ?? json['result']?['end_date'],
    durationDays: json['duration_days'] ?? json['result']?['duration_days'],
    totalPrice: (json['total_price'] ?? json['result']?['total_price'])?.toDouble(),
    notes: json['notes'] ?? json['result']?['notes'],
    confidence: (json['confidence'] ?? json['result']?['confidence'] ?? 0).toDouble(),
    rawText: json['raw_text'] ?? '',
  );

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
  List<Object?> get props => [clientName, toolName, startDate, confidence, rawText];
}
```

### 5. voice_repository.dart

`mobile/rentinhand/lib/data/repositories/voice_repository.dart`

```dart
import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/voice_result_model.dart';

class VoiceRepository {
  final ApiClient _api = ApiClient();

  Future<VoiceResultModel> extractBooking(String text) async {
    try {
      final resp = await _api.dio.post(
        ApiConstants.voiceFillBooking,
        data: {'text': text},
      );
      if (resp.data['success'] == true) {
        return VoiceResultModel.fromJson(resp.data);
      } else {
        throw Exception(resp.data['error'] ?? 'Unknown error');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.message ?? 'Network error');
    }
  }
}
```

### 6. voice_bloc.dart

`mobile/rentinhand/lib/presentation/blocs/voice/voice_bloc.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/voice_repository.dart';
import '../../../data/models/voice_result_model.dart';

// Events
abstract class VoiceEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class VoiceProcessText extends VoiceEvent {
  final String text;
  const VoiceProcessText(this.text);
  @override
  List<Object?> get props => [text];
}

class VoiceReset extends VoiceEvent {}

// States
abstract class VoiceState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VoiceInitial extends VoiceState {}
class VoiceProcessing extends VoiceState {}
class VoiceSuccess extends VoiceState {
  final VoiceResultModel result;
  const VoiceSuccess(this.result);
  @override
  List<Object?> get props => [result];
}
class VoiceError extends VoiceState {
  final String message;
  const VoiceError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class VoiceBloc extends Bloc<VoiceEvent, VoiceState> {
  final VoiceRepository _repository;

  VoiceBloc({VoiceRepository? repository})
      : _repository = repository ?? VoiceRepository(),
        super(VoiceInitial()) {
    on<VoiceProcessText>(_onProcess);
    on<VoiceReset>((_, emit) => emit(VoiceInitial()));
  }

  Future<void> _onProcess(VoiceProcessText event, Emitter<VoiceState> emit) async {
    emit(VoiceProcessing());
    try {
      final result = await _repository.extractBooking(event.text);
      emit(VoiceSuccess(result));
    } catch (e) {
      emit(VoiceError(e.toString()));
    }
  }
}
```

### 7. voice_booking_screen.dart

`mobile/rentinhand/lib/presentation/screens/bookings/voice_booking_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/voice/voice_bloc.dart';
import '../../widgets/voice_mic_button.dart';
import '../bookings/booking_form_screen.dart';

class VoiceBookingScreen extends StatefulWidget {
  const VoiceBookingScreen({super.key});

  @override
  State<VoiceBookingScreen> createState() => _VoiceBookingScreenState();
}

class _VoiceBookingScreenState extends State<VoiceBookingScreen> {
  final _textController = TextEditingController();
  bool _isRecording = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _processVoice() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала введите или произнесите текст')),
      );
      return;
    }
    context.read<VoiceBloc>().add(VoiceProcessText(text));
  }

  void _confirmAndFill(VoiceResultModel result) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Подтверждение'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Уверены что данные верны?', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 12),
            if (result.clientName != null) Text('Клиент: ${result.clientName}'),
            if (result.toolName != null) Text('Инструмент: ${result.toolName}'),
            if (result.startDate != null) Text('Дата: ${result.startDate}'),
            if (result.confidence > 0)
              Text('Уверенность: ${(result.confidence * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Navigate to booking form with pre-filled data
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<VoiceBloc>(),
                    child: BookingFormScreen(voiceResult: result),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Заполнить форму', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Голосовой ввод'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<VoiceBloc, VoiceState>(
          listener: (context, state) {
            if (state is VoiceSuccess) {
              _confirmAndFill(state.result);
            }
            if (state is VoiceError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ошибка: ${state.message}'), backgroundColor: Colors.red),
              );
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Animated mic button
                  VoiceMicButton(
                    onPressed: () {
                      // In a real app: start speech recognition here
                      // For now: simulate with manual text input
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Введите текст в поле ниже и нажмите "Обработать"')),
                      );
                    },
                    isRecording: _isRecording,
                    isProcessing: state is VoiceProcessing,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state is VoiceProcessing ? 'Думаю...' : 'Нажмите 🎤 и говорите',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 32),
                  // Text input as fallback
                  TextField(
                    controller: _textController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Или введите текст вручную...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _processVoice,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: state is VoiceProcessing ? null : _processVoice,
                      icon: state is VoiceProcessing
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.psychology),
                      label: Text(state is VoiceProcessing ? 'Обработка...' : 'Обработать'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Example phrases
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Примеры фраз:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          _example('Аренда перфоратора Макарову на завтра'),
                          _example('Бронирование дрели для компании Техноплюс на 3 дня'),
                          _example('Нужет шуруповерт с 25 марта на неделю'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _example(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: InkWell(
          onTap: () {
            _textController.text = text;
          },
          child: Text('💬 $text', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ),
      );
}
```

### 8. booking_form_screen.dart — принять voiceResult

Изменить `BookingFormScreen`:

```dart
// Добавить параметр voiceResult в конструктор
final VoiceResultModel? voiceResult;

const BookingFormScreen({super.key, this.voiceResult});

// В initState — если voiceResult передан, заполнить поля:
// Заполнение из Voice AI result:
// - voiceResult.clientName → найти clientId по имени
// - voiceResult.toolName → найти toolId по имени
// - voiceResult.startDate → _startDate
// - voiceResult.endDate → _endDate
// - voiceResult.notes → _notesController
```

### 9. Navigation — обновить MainScreen

В `MainScreen` (app.dart):
- Добавить `VoiceBookingScreen` в стек при нажатии FAB
- Bottom Navigation + центральная FAB кнопка 🎤

```dart
// В MainScreen:
floatingActionButton: FloatingActionButton(
  backgroundColor: Colors.orange,
  onPressed: () {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const VoiceBookingScreen()),
    );
  },
  child: const Icon(Icons.mic, color: Colors.white, size: 28),
),
```

---

## Files to create/modify

**CREATE:**
```
mobile/rentinhand/lib/data/models/voice_result_model.dart
mobile/rentinhand/lib/data/repositories/voice_repository.dart
mobile/rentinhand/lib/presentation/blocs/voice/voice_bloc.dart
mobile/rentinhand/lib/presentation/screens/bookings/voice_booking_screen.dart
```

**MODIFY:**
```
backend/src/voice/voice.service.ts     — add 3 extract methods + system prompt
backend/src/voice/voice.controller.ts  — add 3 endpoints
mobile/rentinhand/lib/presentation/screens/bookings/booking_form_screen.dart — accept voiceResult
mobile/rentinhand/lib/app.dart — FAB → VoiceBookingScreen
```

## Criteria
1. Backend: `POST /api/v2/voice/extract-booking` returns JSON with booking fields
2. Mobile: VoiceBookingScreen shows mic button + text input
3. After processing, confirmation dialog shows extracted fields
4. Confirm → BookingFormScreen opens pre-filled
5. flutter analyze: 0 errors
6. Backend compiles without errors
