import 'package:flutter/material.dart';
import '../models/voice_response.dart';

/// Widget za prikaz prepoznatih entiteta
class EntitiesCard extends StatelessWidget {
  final List<Entity> entities;

  const EntitiesCard({
    super.key,
    required this.entities,
  });

  Color _getEntityColor(String label) {
    switch (label) {
      case 'PERSON':
        return Colors.purple.shade100;
      case 'LOC':
      case 'GPE':
        return Colors.orange.shade100;
      case 'ORG':
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (entities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prepoznati Entiteti',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entities
                  .map((entity) => Chip(
                        label: Text('${entity.text} (${entity.label})'),
                        backgroundColor: _getEntityColor(entity.label),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
