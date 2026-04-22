import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../shared/models/evaluation_result.dart';

class AiService {
  AiService({required this.baseUrl});

  final String baseUrl;

  Future<String> transcribeAudio({
    required String audioUrl,
    required String level,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/transcribe-audio'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'audioUrl': audioUrl, 'level': level}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed audio transcription');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return (body['transcript'] ?? '') as String;
  }

  Future<EvaluationResult> evaluateSpeaking({
    required String transcript,
    required String level,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/evaluate-speaking'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'transcript': transcript, 'level': level}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed speaking evaluation');
    }
    return EvaluationResult.fromJson(jsonDecode(res.body));
  }

  Future<EvaluationResult> evaluateWriting({
    required String text,
    required String level,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/evaluate-writing'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text, 'level': level}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed writing evaluation');
    }
    return EvaluationResult.fromJson(jsonDecode(res.body));
  }
}
