import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/voice_result_model.dart';
import '../../blocs/voice/voice_bloc.dart';
import '../../widgets/voice_mic_button.dart';
import 'booking_form_screen.dart';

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
        const SnackBar(content: Text('Введите или произнесите текст')),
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
            Text(
              'Перенести данные в форму бронирования?',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            if (result.clientName != null) Text('👤 Клиент: ${result.clientName}'),
            if (result.toolName != null) Text('🔧 Инструмент: ${result.toolName}'),
            if (result.startDate != null) Text('📅 Дата: ${result.startDate}'),
            if (result.durationDays != null) Text('⏱ Дней: ${result.durationDays}'),
            if (result.notes != null) Text('📝 Заметки: ${result.notes}'),
            const SizedBox(height: 8),
            Text(
              'Уверенность: ${(result.confidence * 100).toStringAsFixed(0)}%',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => BookingFormScreen(voiceResult: result),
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
      child: Builder(
        builder: (ctx) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Голосовой ввод'),
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            body: BlocConsumer<VoiceBloc, VoiceState>(
              bloc: ctx.read<VoiceBloc>(),
              listener: (context, state) {
                if (state is VoiceSuccess) {
                  _confirmAndFill(state.result);
                }
                if (state is VoiceError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Ошибка: ${state.message}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      VoiceMicButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Введите текст в поле и нажмите "Обработать"'),
                            ),
                          );
                        },
                        isRecording: _isRecording,
                        isProcessing: state is VoiceProcessing,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state is VoiceProcessing
                            ? 'Думаю...'
                            : 'Нажмите 🎤 и говорите',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 32),
                      TextField(
                        controller: _textController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Или введите текст вручную...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: state is VoiceProcessing
                              ? null
                              : () => ctx.read<VoiceBloc>().add(VoiceProcessText(_textController.text.trim())),
                          icon: state is VoiceProcessing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.psychology),
                          label: Text(
                            state is VoiceProcessing ? 'Обработка...' : 'Обработать',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '💡 Примеры фраз:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              _example(ctx, 'Аренда перфоратора Макарову на завтра'),
                              _example(ctx, 'Бронирование дрели для компании Техноплюс на 3 дня'),
                              _example(ctx, 'Нужен шуруповерт с 25 марта на неделю'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _example(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: InkWell(
          onTap: () => _textController.text = text,
          child: Text(
            '💬 $text',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
      );
}
