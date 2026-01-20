import 'package:flutter/material.dart';

/// Widget za gumb provjere veze s backend serverom
class ConnectionCheckButton extends StatelessWidget {
  final bool isCheckingConnection;
  final VoidCallback onPressed;

  const ConnectionCheckButton({
    super.key,
    required this.isCheckingConnection,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: OutlinedButton.icon(
        onPressed: isCheckingConnection ? null : onPressed,
        icon: isCheckingConnection
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.wifi_protected_setup),
        label: const Text('Provjeri vezu s backend serverom'),
      ),
    );
  }
}
