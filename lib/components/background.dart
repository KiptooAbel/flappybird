import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/level_manager.dart';

/// Scrolling background that reacts to the current level theme.
class Background extends PositionComponent with HasGameRef<FlappyBirdGame> {
  Background() : super(priority: -10);

  final List<_Cloud> _clouds = [];
  final List<_Star> _stars = [];
  final _rng = Random();

  Color _skyTop = const Color(0xFF29B6F6);
  Color _skyBottom = const Color(0xFFB3E5FC);
  Color _targetSkyTop = const Color(0xFF29B6F6);
  Color _targetSkyBottom = const Color(0xFFB3E5FC);
  double _blendFactor = 1.0;
  double _cloudTimer = 0;
  double _time = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = gameRef.size;
    position = Vector2.zero();
    _applyLevel(gameRef.levelManager.current, instant: true);
    _spawnInitialClouds();
    _spawnStars();
  }

  void triggerLevelTransition(LevelConfig config) {
    _targetSkyTop = config.skyTop;
    _targetSkyBottom = config.skyBottom;
    _blendFactor = 0.0;
  }

  void _applyLevel(LevelConfig config, {bool instant = false}) {
    _targetSkyTop = config.skyTop;
    _targetSkyBottom = config.skyBottom;
    if (instant) {
      _skyTop = config.skyTop;
      _skyBottom = config.skyBottom;
      _blendFactor = 1.0;
    }
  }

  void _spawnInitialClouds() {
    for (int i = 0; i < 5; i++) {
      _clouds.add(_Cloud(
        x: _rng.nextDouble() * size.x,
        y: _rng.nextDouble() * size.y * 0.45 + 20,
        radius: 20 + _rng.nextDouble() * 25,
        speed: 18 + _rng.nextDouble() * 18,
        opacity: 0.65 + _rng.nextDouble() * 0.25,
      ));
    }
  }

  void _spawnStars() {
    _stars.clear();
    for (int i = 0; i < 60; i++) {
      _stars.add(_Star(
        x: _rng.nextDouble() * size.x,
        y: _rng.nextDouble() * size.y * 0.7,
        radius: 0.8 + _rng.nextDouble() * 1.4,
        twinkleOffset: _rng.nextDouble() * 6.28,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    if (_blendFactor < 1.0) {
      _blendFactor = (_blendFactor + dt * 0.8).clamp(0.0, 1.0);
      _skyTop = Color.lerp(_skyTop, _targetSkyTop, _blendFactor)!;
      _skyBottom = Color.lerp(_skyBottom, _targetSkyBottom, _blendFactor)!;
    }

    final cloudSpeed = gameRef.levelManager.current.pipeSpeed * 0.18;
    for (final c in _clouds) {
      c.x -= c.speed * dt * (cloudSpeed / 22.0);
      if (c.x + c.radius * 3 < 0) {
        c.x = size.x + c.radius;
        c.y = _rng.nextDouble() * size.y * 0.45 + 20;
      }
    }

    _cloudTimer += dt;
    if (_cloudTimer > 4.5 && _clouds.length < 7) {
      _cloudTimer = 0;
      _clouds.add(_Cloud(
        x: size.x + 50,
        y: _rng.nextDouble() * size.y * 0.45 + 20,
        radius: 20 + _rng.nextDouble() * 25,
        speed: 18 + _rng.nextDouble() * 18,
        opacity: 0.65 + _rng.nextDouble() * 0.25,
      ));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_skyTop, _skyBottom],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), skyPaint);

    final isNight = gameRef.levelManager.current.level == GameLevel.night;
    if (isNight) {
      for (final s in _stars) {
        final twinkle = (sin(_time * 2.1 + s.twinkleOffset) + 1) / 2;
        final starPaint = Paint()
          ..color = Colors.white.withOpacity(0.4 + twinkle * 0.5);
        canvas.drawCircle(Offset(s.x, s.y), s.radius * (0.8 + twinkle * 0.4), starPaint);
      }
    }

    _drawCelestialBody(canvas);

    final cloudColor = gameRef.levelManager.current.cloudColor;
    for (final c in _clouds) {
      _drawCloud(canvas, c, cloudColor);
    }
  }

  void _drawCelestialBody(Canvas canvas) {
    final level = gameRef.levelManager.current.level;
    final cx = size.x * 0.82;
    final cy = size.y * 0.12;

    if (level == GameLevel.night) {
      final moonPaint = Paint()..color = const Color(0xFFF5F0DC);
      canvas.drawCircle(Offset(cx, cy), 26, moonPaint);
      final shadowPaint = Paint()..color = const Color(0xFFD4CC90).withOpacity(0.55);
      canvas.drawCircle(Offset(cx - 8, cy - 6), 8, shadowPaint);
      canvas.drawCircle(Offset(cx + 10, cy + 8), 5, shadowPaint);
    } else if (level == GameLevel.sunset) {
      final sunPaint = Paint()
        ..color = const Color(0xFFFF7043)
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 8);
      canvas.drawCircle(Offset(size.x * 0.5, size.y * 0.18), 40, sunPaint);
    } else {
      final sunPaint = Paint()
        ..color = const Color(0xFFFFEE58)
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
      canvas.drawCircle(Offset(cx, cy), 28, sunPaint);
    }
  }

  void _drawCloud(Canvas canvas, _Cloud c, Color color) {
    final p = Paint()..color = color.withOpacity(c.opacity);
    canvas.drawCircle(Offset(c.x, c.y), c.radius, p);
    canvas.drawCircle(Offset(c.x + c.radius * 0.75, c.y + c.radius * 0.1), c.radius * 0.78, p);
    canvas.drawCircle(Offset(c.x - c.radius * 0.65, c.y + c.radius * 0.15), c.radius * 0.65, p);
  }
}

class _Cloud {
  double x, y;
  final double radius, speed, opacity;
  _Cloud({required this.x, required this.y, required this.radius, required this.speed, required this.opacity});
}

class _Star {
  final double x, y, radius, twinkleOffset;
  const _Star({required this.x, required this.y, required this.radius, required this.twinkleOffset});
}
