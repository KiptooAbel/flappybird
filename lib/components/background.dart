import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';

class Background extends PositionComponent with HasGameRef<FlappyBirdGame> {
  final Paint skyPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFF87CEEB), // Sky blue
        Color(0xFFE0F6FF), // Light blue
      ],
    ).createShader(const Rect.fromLTWH(0, 0, 500, 800));
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = gameRef.size;
    position = Vector2.zero();
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Update shader with actual size
    skyPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF87CEEB),
        const Color(0xFFE0F6FF),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      skyPaint,
    );
    
    // Draw some simple clouds
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.7);
    
    canvas.drawCircle(Offset(size.x * 0.2, size.y * 0.15), 30, cloudPaint);
    canvas.drawCircle(Offset(size.x * 0.25, size.y * 0.15), 35, cloudPaint);
    canvas.drawCircle(Offset(size.x * 0.3, size.y * 0.15), 30, cloudPaint);
    
    canvas.drawCircle(Offset(size.x * 0.7, size.y * 0.25), 25, cloudPaint);
    canvas.drawCircle(Offset(size.x * 0.75, size.y * 0.25), 30, cloudPaint);
    canvas.drawCircle(Offset(size.x * 0.8, size.y * 0.25), 25, cloudPaint);
  }
}
