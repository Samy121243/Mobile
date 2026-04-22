import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _level = 'A2';
  String _goal = 'both';
  int _minutes = 10;
  bool _loading = false;

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'level': _level,
        'goal': _goal,
        'targetMinutesPerDay': _minutes,
        'onboardingCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup Your Learning Plan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Select your level'),
          DropdownButton<String>(
            value: _level,
            isExpanded: true,
            items: const ['A1', 'A2', 'B1', 'B2']
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) => setState(() => _level = value!),
          ),
          const SizedBox(height: 12),
          const Text('Choose your goal'),
          DropdownButton<String>(
            value: _goal,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'speaking', child: Text('Speaking')),
              DropdownMenuItem(value: 'writing', child: Text('Writing')),
              DropdownMenuItem(value: 'both', child: Text('Both')),
            ],
            onChanged: (value) => setState(() => _goal = value!),
          ),
          const SizedBox(height: 12),
          const Text('Daily target'),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 10, label: Text('10 min')),
              ButtonSegment(value: 15, label: Text('15 min')),
            ],
            selected: {_minutes},
            onSelectionChanged: (values) {
              setState(() => _minutes = values.first);
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _save,
            child: Text(_loading ? 'Saving...' : 'Finish Setup'),
          ),
        ],
      ),
    );
  }
}
