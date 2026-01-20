import 'package:flutter/material.dart';

/// Dialog za odabir Whisper modela
class ModelSelectionDialog extends StatelessWidget {
  final String selectedModel;
  final Function(String) onModelSelected;

  const ModelSelectionDialog({
    super.key,
    required this.selectedModel,
    required this.onModelSelected,
  });

  @override
  Widget build(BuildContext context) {
    String tempSelectedModel = selectedModel;
    
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Odaberi Whisper Model'),
          content: SizedBox(
            width: double.maxFinite,
            child: RadioGroup<String>(
              groupValue: tempSelectedModel,
              onChanged: (value) {
                setDialogState(() {
                  tempSelectedModel = value!;
                });
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: ['tiny', 'base', 'small', 'medium', 'large', 'turbo']
                    .map((model) => ListTile(
                          dense: true,
                          leading: Radio<String>(
                            value: model,
                          ),
                          title: Text(model),
                          onTap: () {
                            setDialogState(() {
                              tempSelectedModel = model;
                            });
                          },
                        ))
                    .toList(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Odustani'),
            ),
            TextButton(
              onPressed: () {
                onModelSelected(tempSelectedModel);
                Navigator.of(context).pop();
              },
              child: const Text('Odaberi'),
            ),
          ],
        );
      },
    );
  }
}
