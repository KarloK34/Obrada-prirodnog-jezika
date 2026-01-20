import 'package:flutter/material.dart';

/// Widget za gumb snimanja
class RecordingButtonWidget extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onTap;

  const RecordingButtonWidget({
    super.key,
    required this.isRecording,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isRecording ? Colors.red : Colors.blue,
            boxShadow: [
              BoxShadow(
                color: (isRecording ? Colors.red : Colors.blue).withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            isRecording ? Icons.stop : Icons.mic,
            size: 60,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
