import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> ensureUserProfile(User user) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;

    await ref.set({
      'uid': user.uid,
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'level': 'A2',
      'goal': 'both',
      'onboardingCompleted': false,
      'targetMinutesPerDay': 10,
      'currentStreak': 0,
      'totalXP': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
