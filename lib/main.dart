import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'game/flappy_bird_game.dart';
import 'managers/game_state.dart';
import 'widgets/game_overlays.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const FlappyBirdApp());
}

class FlappyBirdApp extends StatelessWidget {
  const FlappyBirdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF43A047),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.nunitoTextTheme(),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? const Color(0xFF43A047)
                  : Colors.grey),
          trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? const Color(0xFF81C784)
                  : Colors.grey.shade300),
        ),
      ),
      home: const _GameScreen(),
    );
  }
}

class _GameScreen extends StatefulWidget {
  const _GameScreen();

  @override
  State<_GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<_GameScreen> {
  late FlappyBirdGame _game;

  @override
  void initState() {
    super.initState();
    _game = FlappyBirdGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Flame game canvas ───────────────────────────────────────────────
          GameWidget(game: _game),

          // ── Flutter UI overlays ─────────────────────────────────────────────
          StreamBuilder<void>(
            stream: Stream.periodic(const Duration(milliseconds: 80)),
            builder: (context, _) {
              final state = _game.gameState;
              return Stack(
                children: [
                  if (state == GameState.playing)
                    GameOverlay(game: _game),
                  if (state == GameState.menu)
                    MenuOverlay(game: _game),
                  if (state == GameState.gameOver)
                    GameOverOverlay(game: _game),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
