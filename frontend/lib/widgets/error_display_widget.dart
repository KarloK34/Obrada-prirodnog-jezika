import 'package:flutter/material.dart';

/// Widget za prikaz greške
class ErrorDisplayWidget extends StatelessWidget {
  final String error;

  const ErrorDisplayWidget({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          error,
          style: TextStyle(color: Colors.red.shade900),
        ),
      ),
    );
  }
}
