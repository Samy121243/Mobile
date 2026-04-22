import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadAudio({
    required File file,
    required String uid,
    required String challengeId,
  }) async {
    final ref = _storage.ref().child(
          'audio_submissions/$uid/$challengeId/${DateTime.now().millisecondsSinceEpoch}.m4a',
        );
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
