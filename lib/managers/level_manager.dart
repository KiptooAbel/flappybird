import 'package:flutter/material.dart';

enum GameLevel { day, sunset, night }

/// Configuration data for each game level / theme.
class LevelConfig {
  final GameLevel level;
  final String name;
  final String emoji;

  /// Minimum score required to enter this level.
  final int scoreThreshold;

  // Difficulty parameters
  final double pipeSpeed;
  final double pipeSpawnInterval;
  final double gapHeight;

  // Visual parameters
  final Color skyTop;
  final Color skyBottom;
  final Color pipeColor;
  final Color pipeDark;
  final Color cloudColor;
  final bool showStars;

  const LevelConfig({
    required this.level,
    required this.name,
    required this.emoji,
    required this.scoreThreshold,
    required this.pipeSpeed,
    required this.pipeSpawnInterval,
    required this.gapHeight,
    required this.skyTop,
    required this.skyBottom,
    required this.pipeColor,
    required this.pipeDark,
    required this.cloudColor,
    this.showStars = false,
  });
}

class LevelManager {
  static const List<LevelConfig> levels = [
    LevelConfig(
      level: GameLevel.day,
      name: 'Daytime',
      emoji: '☀️',
      scoreThreshold: 0,
      pipeSpeed: 155.0,
      pipeSpawnInterval: 2.5,
      gapHeight: 155.0,
      skyTop: Color(0xFF29B6F6),
      skyBottom: Color(0xFFB3E5FC),
      pipeColor: Color(0xFF66BB6A),
      pipeDark: Color(0xFF2E7D32),
      cloudColor: Color(0xFFF5F5F5),
    ),
    LevelConfig(
      level: GameLevel.sunset,
      name: 'Sunset',
      emoji: '🌅',
      scoreThreshold: 10,
      pipeSpeed: 195.0,
      pipeSpawnInterval: 2.2,
      gapHeight: 135.0,
      skyTop: Color(0xFFE64A19),
      skyBottom: Color(0xFFFFA726),
      pipeColor: Color(0xFF8D6E63),
      pipeDark: Color(0xFF4E342E),
      cloudColor: Color(0xFFFFCCBC),
    ),
    LevelConfig(
      level: GameLevel.night,
      name: 'Night',
      emoji: '🌙',
      scoreThreshold: 25,
      pipeSpeed: 240.0,
      pipeSpawnInterval: 1.9,
      gapHeight: 115.0,
      skyTop: Color(0xFF0D1B2A),
      skyBottom: Color(0xFF1B3A5C),
      pipeColor: Color(0xFF1565C0),
      pipeDark: Color(0xFF0D47A1),
      cloudColor: Color(0xFF37474F),
      showStars: true,
    ),
  ];

  int _currentIndex = 0;

  LevelConfig get current => levels[_currentIndex];
  int get currentIndex => _currentIndex;

  /// Returns true if the level changed.
  bool updateForScore(int score) {
    int newIndex = 0;
    for (int i = levels.length - 1; i >= 0; i--) {
      if (score >= levels[i].scoreThreshold) {
        newIndex = i;
        break;
      }
    }
    if (newIndex != _currentIndex) {
      _currentIndex = newIndex;
      return true;
    }
    return false;
  }

  void reset() => _currentIndex = 0;

  /// How many points until the next level (null if no next level).
  int? pointsToNextLevel(int score) {
    if (_currentIndex >= levels.length - 1) return null;
    return levels[_currentIndex + 1].scoreThreshold - score;
  }
}
