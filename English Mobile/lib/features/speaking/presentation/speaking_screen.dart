import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/services/ai_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/result_screen.dart';

class SpeakingScreen extends StatefulWidget {
  const SpeakingScreen({
    super.key,
    required this.prompt,
    required this.level,
  });

  final String prompt;
  final String level;

  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AiService _ai = AiService(baseUrl: 'https://your-api-url.com');
  final StorageService _storage = StorageService();
  final FirestoreService _firestore = FirestoreService();

  bool _isRecording = false;
  String? _localPath;

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission denied')),
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/speaking_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

    setState(() {
      _isRecording = true;
      _localPath = path;
    });
  }

  Future<void> _stopAndEvaluate() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final path = await _recorder.stop();
    setState(() => _isRecording = false);

    final finalPath = path ?? _localPath;
    if (finalPath == null) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final challengeId =
          'daily-${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}';

      final audioUrl = await _storage.uploadAudio(
        file: File(finalPath),
        uid: uid,
        challengeId: challengeId,
      );

      final transcript = await _ai.transcribeAudio(
        audioUrl: audioUrl,
        level: widget.level,
      );

      final result = await _ai.evaluateSpeaking(
        transcript: transcript,
        level: widget.level,
      );

      await _firestore.saveSpeakingSubmission(
        uid: uid,
        challengeId: challengeId,
        audioUrl: audioUrl,
        transcript: transcript,
        result: result,
      );

      if (!mounted) return;
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            title: 'Speaking Result',
            score1Label: 'Pronunciation',
            score2Label: 'Fluency',
            score3Label: 'Vocabulary',
            result: result,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to process speaking task')),
      );
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = _isRecording ? Icons.mic : Icons.mic_none;
    final color = _isRecording ? Colors.red : Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Speaking Practice')),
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
            const SizedBox(height: 24),
            Icon(icon, size: 96, color: color),
            const SizedBox(height: 12),
            Text(_isRecording ? 'Recording...' : 'Tap to start recording'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isRecording ? _stopAndEvaluate : _startRecording,
              icon: Icon(_isRecording ? Icons.stop : Icons.fiber_manual_record),
              label: Text(_isRecording ? 'Stop & Evaluate' : 'Start Recording'),
            ),
          ],
        ),
      ),
    );
  }
}
