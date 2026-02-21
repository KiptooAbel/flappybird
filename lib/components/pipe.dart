import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/game_state.dart';

class Pipe extends PositionComponent with HasGameRef<FlappyBirdGame> {
  Pipe({required Vector2 position, required this.speed, required this.gapHeight})
      : super(position: position);

  final double speed;
  final double gapHeight;

  static const double pipeWidth = 62;
  static const double minPipeHeight = 80;

  late double gapY;
  late PipeSection topPipe;
  late PipeSection bottomPipe;
  bool scored = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final maxY = gameRef.size.y - 120 - gapHeight - minPipeHeight;
    final minY = minPipeHeight;
    gapY = minY + Random().nextDouble() * (maxY - minY);

    final pipeColor = gameRef.levelManager.current.pipeColor;
    final pipeDark = gameRef.levelManager.current.pipeDark;

    topPipe = PipeSection(
      position: Vector2(0, 0),
      size: Vector2(pipeWidth, gapY),
      capAtBottom: true,
      pipeColor: pipeColor,
      pipeDark: pipeDark,
    );
    add(topPipe);

    bottomPipe = PipeSection(
      position: Vector2(0, gapY + gapHeight),
      size: Vector2(pipeWidth, gameRef.size.y - gapY - gapHeight - 120),
      capAtBottom: false,
      pipeColor: pipeColor,
      pipeDark: pipeDark,
    );
    add(bottomPipe);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.gameState == GameState.playing) {
      position.x -= speed * dt;
      if (!scored && position.x + pipeWidth < gameRef.bird.position.x) {
        scored = true;
        gameRef.incrementScore();
      }
    }
  }
}

class PipeSection extends PositionComponent with CollisionCallbacks {
  PipeSection({
    required super.position,
    required super.size,
    required this.capAtBottom,
    required this.pipeColor,
    required this.pipeDark,
  });

  final bool capAtBottom;
  final Color pipeColor;
  final Color pipeDark;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final bodyPaint = Paint()..color = pipeColor;
    final darkPaint = Paint()..color = pipeDark;
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.18);
    final capHeight = 22.0;
    final capExtraW = 9.0;

    if (capAtBottom) {
      // Body
      canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(0, 0, size.x, size.y - capHeight)),
        bodyPaint,
      );
      // Left highlight stripe
      canvas.drawRect(Rect.fromLTWH(4, 0, 10, size.y - capHeight), highlightPaint);
      // Cap
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-capExtraW / 2, size.y - capHeight, size.x + capExtraW, capHeight),
          const Radius.circular(5),
        ),
        bodyPaint,
      );
      // Cap dark outline top
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-capExtraW / 2, size.y - capHeight, size.x + capExtraW, 4),
          const Radius.circular(5),
        ),
        darkPaint,
      );
    } else {
      // Cap
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-capExtraW / 2, 0, size.x + capExtraW, capHeight),
          const Radius.circular(5),
        ),
        bodyPaint,
      );
      // Cap dark outline bottom
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-capExtraW / 2, capHeight - 4, size.x + capExtraW, 4),
          const Radius.circular(5),
        ),
        darkPaint,
      );
      // Body
      canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(0, capHeight, size.x, size.y - capHeight)),
        bodyPaint,
      );
      // Left highlight stripe
      canvas.drawRect(Rect.fromLTWH(4, capHeight, 10, size.y - capHeight), highlightPaint);
    }
  }
}
