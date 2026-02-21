import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/bird.dart';
import '../components/ground.dart';
import '../components/background.dart';
import '../components/pipe.dart';
import '../managers/game_state.dart';
import '../managers/audio_manager.dart';
import '../managers/settings_manager.dart';
import '../managers/level_manager.dart';
import '../managers/reward_manager.dart';

class FlappyBirdGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  late Bird bird;
  late Ground ground;
  late Background background;
  late AudioManager audioManager;
  late SettingsManager settingsManager;

  // Eagerly constructed so Flutter overlays can read them before onLoad() resolves.
  final LevelManager levelManager = LevelManager();
  final RewardManager rewardManager = RewardManager();

  GameState gameState = GameState.menu;
  int score = 0;
  int highScore = 0;

  double pipeSpawnTimer = 0;
  final List<Pipe> pipes = [];

  // Level-change notification (read by UI overlay)
  bool levelUpTriggered = false;
  String levelUpName = '';
  String levelUpEmoji = '';

  // Last run's newly-unlocked achievements (read by game-over overlay)
  List<String> newAchievements = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // levelManager & rewardManager already constructed at field level.
    await rewardManager.load();

    settingsManager = SettingsManager();
    await settingsManager.loadSettings();

    await loadHighScore();

    // Add visual components FIRST so the game renders even if audio fails.
    background = Background();
    add(background);

    ground = Ground();
    add(ground);

    bird = Bird(position: Vector2(size.x * 0.35, size.y * 0.5));
    add(bird);

    // Audio is non-fatal: a missing asset never crashes onLoad.
    audioManager = AudioManager();
    try {
      await audioManager.initialize();
    } catch (_) {
      // Audio unavailable; game continues silently.
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameState == GameState.playing) {
      final cfg = levelManager.current;

      // Spawn pipes
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer > cfg.pipeSpawnInterval) {
        pipeSpawnTimer = 0;
        _spawnPipe();
      }

      // Remove off-screen pipes
      pipes.removeWhere((pipe) {
        if (pipe.position.x < -120) {
          pipe.removeFromParent();
          return true;
        }
        return false;
      });
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    switch (gameState) {
      case GameState.menu:
        startGame();
        break;
      case GameState.playing:
        bird.flap();
        if (settingsManager.soundEnabled) audioManager.playFlap();
        break;
      case GameState.gameOver:
        restartGame();
        break;
    }
  }

  void startGame() {
    gameState = GameState.playing;
    score = 0;
    pipeSpawnTimer = 0;
    levelManager.reset();
    bird.reset();
    levelUpTriggered = false;
    newAchievements = [];

    if (settingsManager.musicEnabled) audioManager.playBackgroundMusic();
  }

  void gameOver() {
    if (gameState != GameState.gameOver) {
      gameState = GameState.gameOver;

      if (settingsManager.soundEnabled) audioManager.playDie();
      audioManager.stopBackgroundMusic();

      if (score > highScore) {
        highScore = score;
        saveHighScore();
      }

      // Process rewards
      newAchievements = rewardManager.processRun(score);
      rewardManager.save();
    }
  }

  void restartGame() {
    for (final pipe in pipes) { pipe.removeFromParent(); }
    pipes.clear();
    pipeSpawnTimer = 0;
    levelUpTriggered = false;
    newAchievements = [];
    startGame();
  }

  void _spawnPipe() {
    final cfg = levelManager.current;
    final pipe = Pipe(
      position: Vector2(size.x + 60, 0),
      speed: cfg.pipeSpeed,
      gapHeight: cfg.gapHeight,
    );
    add(pipe);
    pipes.add(pipe);
  }

  void incrementScore() {
    score++;
    if (settingsManager.soundEnabled) audioManager.playPoint();

    // Check level transition
    if (levelManager.updateForScore(score)) {
      background.triggerLevelTransition(levelManager.current);
      levelUpTriggered = true;
      levelUpName = levelManager.current.name;
      levelUpEmoji = levelManager.current.emoji;
      if (settingsManager.soundEnabled) audioManager.playLevelUp();
    }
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
