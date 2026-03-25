import 'package:flutter/material.dart';

class VoiceMicButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isRecording;
  final bool isProcessing;

  const VoiceMicButton({
    super.key,
    required this.onPressed,
    this.isRecording = false,
    this.isProcessing = false,
  });

  @override
  State<VoiceMicButton> createState() => _VoiceMicButtonState();
}

class _VoiceMicButtonState extends State<VoiceMicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(VoiceMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isRecording && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isRecording ? _scaleAnimation.value : 1.0,
          child: GestureDetector(
            onTap: widget.isProcessing ? null : widget.onPressed,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: widget.isProcessing
                    ? Colors.grey
                    : widget.isRecording
                        ? Colors.red
                        : Colors.orange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (widget.isRecording
                            ? Colors.red
                            : Colors.orange)
                        .withValues(alpha: 0.4),
                    blurRadius: widget.isRecording ? 20 : 10,
                    spreadRadius: widget.isRecording ? 5 : 2,
                  ),
                ],
              ),
              child: Icon(
                widget.isProcessing
                    ? Icons.hourglass_empty
                    : Icons.mic,
                size: 40,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}
