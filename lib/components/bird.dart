import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/game_state.dart';
import 'pipe.dart'; // for PipeSection

class Bird extends PositionComponent with HasGameRef<FlappyBirdGame>, CollisionCallbacks {
  Bird({required Vector2 position}) : super(position: position, size: Vector2(40, 30));
  
  static const double gravity = 1000; // pixels per second squared
  static const double jumpVelocity = -400; // pixels per second
  static const double maxFallSpeed = 600;
  static const double rotationSpeed = 3.0;
  
  double velocity = 0;
  double targetRotation = 0;
  double currentRotation = 0;
  double animationTimer = 0;
  int currentFrame = 0;
  
  // Bird colors for animation
  final List<Color> birdColors = [
    Colors.yellow,
    Colors.yellow.shade700,
    Colors.yellow.shade600,
  ];
  
  final Paint birdPaint = Paint()..color = Colors.yellow;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Add collision detection
    add(RectangleHitbox());
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Animate bird wings
    animationTimer += dt;
    if (animationTimer > 0.1) {
      animationTimer = 0;
      currentFrame = (currentFrame + 1) % 3;
    }
    
    if (gameRef.gameState == GameState.playing) {
      // Apply gravity
      velocity += gravity * dt;
      
      // Clamp velocity
      if (velocity > maxFallSpeed) {
        velocity = maxFallSpeed;
      }
      
      // Update position
      position.y += velocity * dt;
      
      // Update rotation based on velocity
      if (velocity < 0) {
        targetRotation = -0.5; // Tilt up
      } else {
        targetRotation = 0.5; // Tilt down
      }
      
      // Smooth rotation
      currentRotation += (targetRotation - currentRotation) * rotationSpeed * dt;
      angle = currentRotation;
      
      // Check if bird hit the ground
      if (position.y > gameRef.size.y - 120) { // Ground height
        gameRef.gameOver();
      }
      
      // Check if bird hit the ceiling
      if (position.y < 0) {
        position.y = 0;
        velocity = 0;
      }
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Animate bird color
    birdPaint.color = birdColors[currentFrame];
    
    // Draw the bird body
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x / 2,
      birdPaint,
    );
    
    // Draw wing (animated)
    final wingPaint = Paint()..color = Colors.orange.shade700;
    final wingOffset = currentFrame == 1 ? -2.0 : 0.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x * 0.3, size.y / 2 + wingOffset),
        width: 12,
        height: 8,
      ),
      wingPaint,
    );
    
    // Draw eye
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(
      Offset(size.x * 0.7, size.y * 0.35),
      3,
      eyePaint,
    );
    
    // Draw eye shine
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(size.x * 0.75, size.y * 0.3),
      1.5,
      shinePaint,
    );
    
    // Draw beak
    final beakPaint = Paint()..color = Colors.orange;
    final beakPath = Path()
      ..moveTo(size.x, size.y / 2)
      ..lineTo(size.x + 8, size.y / 2 - 3)
      ..lineTo(size.x + 8, size.y / 2 + 3)
      ..close();
    canvas.drawPath(beakPath, beakPaint);
  }
  
  void flap() {
    velocity = jumpVelocity;
  }
  
  void reset() {
    position.y = gameRef.size.y * 0.5;
    velocity = 0;
    currentRotation = 0;
    angle = 0;
  }
  
  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PipeSection) {
      gameRef.gameOver();
    }
  }
}
