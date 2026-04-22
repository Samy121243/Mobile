import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/services/ai_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/widgets/result_screen.dart';

class WritingScreen extends StatefulWidget {
  const WritingScreen({
    super.key,
    required this.prompt,
    required this.level,
  });

  final String prompt;
  final String level;

  @override
  State<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends State<WritingScreen> {
  final TextEditingController _controller = TextEditingController();
  final AiService _ai = AiService(baseUrl: 'https://your-api-url.com');
  final FirestoreService _firestore = FirestoreService();

  Future<void> _submitWriting() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final result = await _ai.evaluateWriting(
        text: text,
        level: widget.level,
      );

      final challengeId =
          'daily-${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}';

      await _firestore.saveWritingSubmission(
        uid: uid,
        challengeId: challengeId,
        originalText: text,
        result: result,
      );

      if (!mounted) return;
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            title: 'Writing Result',
            score1Label: 'Grammar',
            score2Label: 'Coherence',
            score3Label: 'Lexical Range',
            result: result,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong, try again.')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Writing Practice')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Prompt: ${widget.prompt}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Start writing here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitWriting,
                child: const Text('Check My Writing'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
