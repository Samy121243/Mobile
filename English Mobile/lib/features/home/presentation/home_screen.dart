import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/services/challenge_service.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../speaking/presentation/speaking_screen.dart';
import '../../writing/presentation/writing_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final data = snap.data!.data() ?? <String, dynamic>{};
        final level = (data['level'] ?? 'A2') as String;
        final goal = (data['goal'] ?? 'both') as String;
        final streak = (data['currentStreak'] ?? 0) as int;
        final xp = (data['totalXP'] ?? 0) as int;

        final prompts = ChallengeService().getDailyPrompt(level: level, goal: goal);
        final speakingPrompt = prompts['speaking']!;
        final writingPrompt = prompts['writing']!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('FluentSpark'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async => FirebaseAuth.instance.signOut(),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  title: Text('Level: $level'),
                  subtitle: Text('Streak: $streak days | XP: $xp'),
                  trailing: const Icon(Icons.local_fire_department),
                ),
              ),
              const SizedBox(height: 12),
              if (goal == 'speaking' || goal == 'both')
                _challengeCard(
                  context,
                  title: 'Speaking Challenge',
                  subtitle: speakingPrompt,
                  buttonText: 'Start Speaking',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SpeakingScreen(
                          prompt: speakingPrompt,
                          level: level,
                        ),
                      ),
                    );
                  },
                ),
              if (goal == 'writing' || goal == 'both') ...[
                const SizedBox(height: 12),
                _challengeCard(
                  context,
                  title: 'Writing Challenge',
                  subtitle: writingPrompt,
                  buttonText: 'Start Writing',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WritingScreen(
                          prompt: writingPrompt,
                          level: level,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _challengeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
