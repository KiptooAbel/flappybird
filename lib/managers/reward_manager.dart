import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Medal tiers ────────────────────────────────────────────────────────────────

enum Medal { none, bronze, silver, gold, diamond }

extension MedalExtension on Medal {
  String get label {
    switch (this) {
      case Medal.none:    return 'No Medal';
      case Medal.bronze:  return 'Bronze';
      case Medal.silver:  return 'Silver';
      case Medal.gold:    return 'Gold';
      case Medal.diamond: return 'Diamond';
    }
  }

  String get emoji {
    switch (this) {
      case Medal.none:    return '';
      case Medal.bronze:  return '🥉';
      case Medal.silver:  return '🥈';
      case Medal.gold:    return '🥇';
      case Medal.diamond: return '💎';
    }
  }

  Color get color {
    switch (this) {
      case Medal.none:    return Colors.grey;
      case Medal.bronze:  return const Color(0xFFCD7F32);
      case Medal.silver:  return const Color(0xFFC0C0C0);
      case Medal.gold:    return const Color(0xFFFFD700);
      case Medal.diamond: return const Color(0xFF00E5FF);
    }
  }
}

// ── Achievement definition ─────────────────────────────────────────────────────

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final int scoreRequired;
  bool unlocked;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.scoreRequired,
    this.unlocked = false,
  });
}

// ── RewardManager ──────────────────────────────────────────────────────────────

class RewardManager {
  int totalCoins = 0;
  int totalGames = 0;

  final List<Achievement> achievements = [
    Achievement(
      id: 'first_flight',
      title: 'First Flight',
      description: 'Play your very first game',
      emoji: '🐣',
      scoreRequired: 0,
    ),
    Achievement(
      id: 'score_5',
      title: 'Fledgling',
      description: 'Score 5 points in one run',
      emoji: '🐦',
      scoreRequired: 5,
    ),
    Achievement(
      id: 'score_10',
      title: 'Sky Rookie',
      description: 'Reach Level 2 (score 10)',
      emoji: '🌤️',
      scoreRequired: 10,
    ),
    Achievement(
      id: 'score_25',
      title: 'Storm Rider',
      description: 'Reach Level 3 (score 25)',
      emoji: '🌙',
      scoreRequired: 25,
    ),
    Achievement(
      id: 'score_50',
      title: 'Legendary Bird',
      description: 'Score 50 points – the ultimate challenge',
      emoji: '🏆',
      scoreRequired: 50,
    ),
  ];

  // ── Medal logic ──────────────────────────────────────────────────────────────

  Medal medalForScore(int score) {
    if (score >= 40) return Medal.diamond;
    if (score >= 20) return Medal.gold;
    if (score >= 10) return Medal.silver;
    if (score >= 1)  return Medal.bronze;
    return Medal.none;
  }

  // ── Process a completed run ──────────────────────────────────────────────────

  /// Call after each run. Returns newly unlocked achievement IDs.
  List<String> processRun(int score) {
    totalCoins += score;
    totalGames++;

    final newlyUnlocked = <String>[];

    for (final ach in achievements) {
      if (!ach.unlocked && score >= ach.scoreRequired) {
        ach.unlocked = true;
        newlyUnlocked.add(ach.id);
      }
    }

    // 'first_flight' unlocks after any run no matter the score
    final firstFlight = achievements.firstWhere((a) => a.id == 'first_flight');
    if (!firstFlight.unlocked) {
      firstFlight.unlocked = true;
      if (!newlyUnlocked.contains('first_flight')) {
        newlyUnlocked.add('first_flight');
      }
    }

    return newlyUnlocked;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  int get unlockedCount => achievements.where((a) => a.unlocked).length;

  Achievement? achievementById(String id) {
    try {
      return achievements.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Persistence ─────────────────────────────────────────────────────────────

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    totalCoins = prefs.getInt('totalCoins') ?? 0;
    totalGames = prefs.getInt('totalGames') ?? 0;
    for (final ach in achievements) {
      ach.unlocked = prefs.getBool('ach_${ach.id}') ?? false;
    }
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalCoins', totalCoins);
    await prefs.setInt('totalGames', totalGames);
    for (final ach in achievements) {
      await prefs.setBool('ach_${ach.id}', ach.unlocked);
    }
  }
}
