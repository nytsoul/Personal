import 'dart:math';

class PromptService {
  static final Map<String, List<String>> _modePrompts = {
    'General': [
      "What made you smile today?",
      "What was the hardest part of today?",
      "Who did you connect with?",
      "What are you grateful for right now?",
      "Did you learn something new?",
    ],
    'Student': [
      "What concept challenged you today?",
      "Did you manage your study time well?",
      "What's one academic win you had?",
      "How is your exam stress level?",
      "Did you take enough breaks?",
    ],
    'Professional': [
      "What was your biggest win at work?",
      "Did you handle conflict well today?",
      "What skill did you improve?",
      "Did you maintain work-life balance?",
      "What's the main goal for tomorrow?",
    ],
    'Wellness': [
      "How did your body feel today?",
      "Did you stay hydrated and active?",
      "What emotion dominated your day?",
      "Did you practice mindfulness?",
      "What is one thing you love about yourself?",
    ],
  };

  static String getRandomPrompt(String mode) {
    final list = _modePrompts[mode] ?? _modePrompts['General']!;
    return list[DateTime.now().millisecondsSinceEpoch % list.length];
  }
}
