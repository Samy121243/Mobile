import 'package:flutter/material.dart';

import '../models/evaluation_result.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.title,
    required this.score1Label,
    required this.score2Label,
    required this.score3Label,
    required this.result,
  });

  final String title;
  final String score1Label;
  final String score2Label;
  final String score3Label;
  final EvaluationResult result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _scoreCard(score1Label, result.score1),
          _scoreCard(score2Label, result.score2),
          _scoreCard(score3Label, result.score3),
          const SizedBox(height: 12),
          Text('Feedback', style: Theme.of(context).textTheme.titleMedium),
          ...result.feedback.map(
            (item) => ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(item),
            ),
          ),
          if (result.improvedText.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Improved Version',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(result.improvedText),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _scoreCard(String label, int score) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text('$score/100'),
      ),
    );
  }
}
