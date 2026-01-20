import 'package:flutter/material.dart';
import '../models/voice_response.dart';

/// Widget za prikaz ključnih riječi
class KeywordsCard extends StatelessWidget {
  final Keywords keywords;

  const KeywordsCard({
    super.key,
    required this.keywords,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ključne Riječi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (keywords.nouns.isNotEmpty) ...[
              Text(
                'Imenice:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: keywords.nouns
                    .map((noun) => Chip(
                          label: Text(noun),
                          backgroundColor: Colors.blue.shade100,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (keywords.verbs.isNotEmpty) ...[
              Text(
                'Glagoli:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: keywords.verbs
                    .map((verb) => Chip(
                          label: Text(verb),
                          backgroundColor: Colors.green.shade100,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (keywords.properNouns.isNotEmpty) ...[
              Text(
                'Vlastite imenice:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: keywords.properNouns
                    .map((properNoun) => Chip(
                          label: Text(properNoun),
                          backgroundColor: Colors.purple.shade100,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
