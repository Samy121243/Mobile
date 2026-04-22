import 'package:cloud_firestore/cloud_firestore.dart';

import '../../shared/models/evaluation_result.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveWritingSubmission({
    required String uid,
    required String challengeId,
    required String originalText,
    required EvaluationResult result,
  }) async {
    await _db.collection('writing_submissions').add({
      'uid': uid,
      'challengeId': challengeId,
      'originalText': originalText,
      'scores': {
        'grammar': result.score1,
        'coherence': result.score2,
        'lexicalRange': result.score3,
      },
      'feedback': result.feedback,
      'improvedVersion': result.improvedText,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveSpeakingSubmission({
    required String uid,
    required String challengeId,
    required String audioUrl,
    required String transcript,
    required EvaluationResult result,
  }) async {
    await _db.collection('speaking_submissions').add({
      'uid': uid,
      'challengeId': challengeId,
      'audioUrl': audioUrl,
      'transcript': transcript,
      'scores': {
        'pronunciation': result.score1,
        'fluency': result.score2,
        'vocabulary': result.score3,
      },
      'feedback': result.feedback,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
