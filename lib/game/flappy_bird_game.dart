import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/bird.dart';
import '../components/ground.dart';
import '../components/background.dart';
import '../components/pipe.dart';
import '../managers/game_state.dart';

class FlappyBirdGame extends FlameGame with TapDetector, HasCollisionDetection {
  late Bird bird;
  late Ground ground;
  late Background background;
  
  GameState gameState = GameState.menu;
  int score = 0;
  int highScore = 0;
  
  double pipeSpawnTimer = 0;
  final double pipeSpawnInterval = 2.5; // seconds
  final List<Pipe> pipes = [];
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Load high score
    await loadHighScore();
    
    // Add background
    background = Background();
    add(background);
    
    // Add ground
    ground = Ground();
    add(ground);
    
    // Add bird
    bird = Bird(position: Vector2(size.x * 0.35, size.y * 0.5));
    add(bird);
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameState == GameState.playing) {
      // Spawn pipes
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer > pipeSpawnInterval) {
        pipeSpawnTimer = 0;
        spawnPipe();
      }
      
      // Remove off-screen pipes
      pipes.removeWhere((pipe) {
        if (pipe.position.x < -100) {
          pipe.removeFromParent();
          return true;
        }
        return false;
      });
    }
  }
  
  @override
  void onTap() {
    super.onTap();
    
    switch (gameState) {
      case GameState.menu:
        startGame();
        break;
      case GameState.playing:
        bird.flap();
        break;
      case GameState.gameOver:
        restartGame();
        break;
    }
  }
  
  void startGame() {
    gameState = GameState.playing;
    score = 0;
    bird.reset();
  }
  
  void gameOver() {
    if (gameState != GameState.gameOver) {
      gameState = GameState.gameOver;
      
      // Update high score
      if (score > highScore) {
        highScore = score;
        saveHighScore();
      }
    }
  }
  
  void restartGame() {
    // Remove all pipes
    for (var pipe in pipes) {
      pipe.removeFromParent();
    }
    pipes.clear();
    
    pipeSpawnTimer = 0;
    startGame();
  }
  
  void spawnPipe() {
    final pipe = Pipe(position: Vector2(size.x + 50, 0));
    add(pipe);
    pipes.add(pipe);
  }
  
  void incrementScore() {
    score++;
  }
  
  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('highScore') ?? 0;
  }
  
  Future<void> saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', highScore);
  }
}
