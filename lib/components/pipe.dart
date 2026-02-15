import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/game_state.dart';

class Pipe extends PositionComponent with HasGameRef<FlappyBirdGame> {
  Pipe({required Vector2 position}) : super(position: position);
  
  static const double pipeWidth = 60;
  static const double gapHeight = 150;
  static const double scrollSpeed = 150; // pixels per second
  static const double minPipeHeight = 80;
  
  late double gapY;
  late PipeTop topPipe;
  late PipeBottom bottomPipe;
  bool scored = false;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Calculate random gap position
    final maxY = gameRef.size.y - 120 - gapHeight - minPipeHeight; // Account for ground
    final minY = minPipeHeight;
    gapY = minY + Random().nextDouble() * (maxY - minY);
    
    // Add top pipe
    topPipe = PipeTop(
      position: Vector2(0, 0),
      size: Vector2(pipeWidth, gapY),
    );
    add(topPipe);
    
    // Add bottom pipe
    bottomPipe = PipeBottom(
      position: Vector2(0, gapY + gapHeight),
      size: Vector2(pipeWidth, gameRef.size.y - gapY - gapHeight - 120),
    );
    add(bottomPipe);
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameRef.gameState == GameState.playing) {
      // Move pipe to the left
      position.x -= scrollSpeed * dt;
      
      // Check if bird passed the pipe
      if (!scored && position.x + pipeWidth < gameRef.bird.position.x) {
        scored = true;
        gameRef.incrementScore();
      }
    }
  }
}

class PipeTop extends PositionComponent with CollisionCallbacks {
  PipeTop({required super.position, required super.size});
  
  final Paint pipePaint = Paint()..color = Colors.green;
  final Paint borderPaint = Paint()
    ..color = Colors.green.shade800
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Draw pipe body
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), pipePaint);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), borderPaint);
    
    // Draw pipe cap
    final capHeight = 20.0;
    final capWidth = size.x + 8;
    canvas.drawRect(
      Rect.fromLTWH(-4, size.y - capHeight, capWidth, capHeight),
      pipePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(-4, size.y - capHeight, capWidth, capHeight),
      borderPaint,
    );
  }
}

class PipeBottom extends PositionComponent with CollisionCallbacks {
  PipeBottom({required super.position, required super.size});
  
  final Paint pipePaint = Paint()..color = Colors.green;
  final Paint borderPaint = Paint()
    ..color = Colors.green.shade800
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Draw pipe cap
    final capHeight = 20.0;
    final capWidth = size.x + 8;
    canvas.drawRect(
      Rect.fromLTWH(-4, 0, capWidth, capHeight),
      pipePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(-4, 0, capWidth, capHeight),
      borderPaint,
    );
    
    // Draw pipe body
    canvas.drawRect(Rect.fromLTWH(0, capHeight, size.x, size.y - capHeight), pipePaint);
    canvas.drawRect(Rect.fromLTWH(0, capHeight, size.x, size.y - capHeight), borderPaint);
  }
}
