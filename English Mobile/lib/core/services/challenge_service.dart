class ChallengeService {
  Map<String, String> getDailyPrompt({
    required String level,
    required String goal,
  }) {
    final speakingByLevel = <String, String>{
      'A1': 'Introduce yourself in simple sentences.',
      'A2': 'Describe your daily routine for 60 seconds.',
      'B1': 'Talk about a challenge you solved recently.',
      'B2': 'Discuss advantages and disadvantages of remote work.',
    };

    final writingByLevel = <String, String>{
      'A1': 'Write 60 words about your family.',
      'A2': 'Write 100 words about your favorite place.',
      'B1': 'Write a short opinion paragraph about social media.',
      'B2': 'Write 150 words comparing online and offline learning.',
    };

    return {
      'speaking': speakingByLevel[level] ?? speakingByLevel['A2']!,
      'writing': writingByLevel[level] ?? writingByLevel['A2']!,
      'goal': goal,
    };
  }
}
