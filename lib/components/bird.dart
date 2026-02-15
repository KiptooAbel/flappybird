import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/flappy_bird_game.dart';
import '../managers/game_state.dart';

class Bird extends PositionComponent with HasGameRef<FlappyBirdGame>, CollisionCallbacks {
  Bird({required Vector2 position}) : super(position: position, size: Vector2(40, 30));
  
  static const double gravity = 1000; // pixels per second squared
  static const double jumpVelocity = -400; // pixels per second
  static const double maxFallSpeed = 600;
  static const double rotationSpeed = 3.0;
  
  double velocity = 0;
  double targetRotation = 0;
  double currentRotation = 0;
  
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
    
    // Draw the bird as a simple circle for now
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x / 2,
      birdPaint,
    );
    
    // Draw eye
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(
      Offset(size.x * 0.7, size.y * 0.35),
      3,
      eyePaint,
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
    
    // Handle collision with pipes
    if (other is Pipe) {
      gameRef.gameOver();
    }
  }
}
