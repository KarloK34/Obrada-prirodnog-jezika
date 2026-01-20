import 'package:flutter/material.dart';

/// Widget za prikaz statusnog teksta
class StatusTextWidget extends StatelessWidget {
  final bool isRecording;
  final bool isProcessing;
  final bool isCheckingConnection;

  const StatusTextWidget({
    super.key,
    required this.isRecording,
    required this.isProcessing,
    required this.isCheckingConnection,
  });

  @override
  Widget build(BuildContext context) {
    String statusText;
    if (isRecording) {
      statusText = 'Snimanje u tijeku...';
    } else if (isProcessing) {
      statusText = 'Obrađujem...';
    } else if (isCheckingConnection) {
      statusText = 'Provjeravam vezu...';
    } else {
      statusText = 'Pritisnite za snimanje';
    }

    return Center(
      child: Text(
        statusText,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
