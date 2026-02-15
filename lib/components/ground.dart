import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/game_state.dart';

class Ground extends PositionComponent with HasGameRef<FlappyBirdGame> {
  static const double groundHeight = 120;
  static const double scrollSpeed = 150;
  
  double scrollOffset = 0;
  final Paint groundPaint = Paint()..color = Colors.brown.shade600;
  final Paint grassPaint = Paint()..color = Colors.green.shade700;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(gameRef.size.x, groundHeight);
    position = Vector2(0, gameRef.size.y - groundHeight);
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameRef.gameState == GameState.playing) {
      scrollOffset += scrollSpeed * dt;
      
      // Reset scroll for seamless looping
      if (scrollOffset > gameRef.size.x) {
        scrollOffset = 0;
      }
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Draw grass layer
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, 20),
      grassPaint,
    );
    
    // Draw ground
    canvas.drawRect(
      Rect.fromLTWH(0, 20, size.x, size.y - 20),
      groundPaint,
    );
    
    // Draw some decorative lines
    final linePaint = Paint()
      ..color = Colors.brown.shade800
      ..strokeWidth = 2;
    
    for (var i = 0; i < size.x / 50; i++) {
      final x = (i * 50 - scrollOffset) % size.x;
      canvas.drawLine(
        Offset(x, 20),
        Offset(x, size.y),
        linePaint,
      );
    }
  }
}
