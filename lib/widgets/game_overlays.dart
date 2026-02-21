import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../game/flappy_bird_game.dart';
import '../managers/reward_manager.dart';

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// SHARED HELPERS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

TextStyle _pixelStyle({
  double size = 20,
  Color color = Colors.white,
  double letterSpacing = 1.2,
}) =>
    GoogleFonts.pressStart2p(
      fontSize: size,
      color: color,
      letterSpacing: letterSpacing,
      shadows: [
        Shadow(blurRadius: 0, color: Colors.black.withOpacity(0.6), offset: const Offset(2, 2)),
      ],
    );

TextStyle _labelStyle({double size = 15, Color color = Colors.white}) =>
    GoogleFonts.nunito(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w700,
      shadows: [
        Shadow(blurRadius: 3, color: Colors.black.withOpacity(0.45), offset: const Offset(1, 1)),
      ],
    );

BoxDecoration _cardDecoration({Color? color, double radius = 18}) => BoxDecoration(
      color: color ?? const Color(0xFFEFF6ED),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0xFF8B6914), width: 3),
      boxShadow: const [
        BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 5)),
      ],
    );

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// HUD OVERLAY  (shown while playing)
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class GameOverlay extends StatefulWidget {
  final FlappyBirdGame game;
  const GameOverlay({super.key, required this.game});

  @override
  State<GameOverlay> createState() => _GameOverlayState();
}

class _GameOverlayState extends State<GameOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _scoreAnim;
  int _lastScore = 0;
  bool _showLevelUp = false;

  @override
  void initState() {
    super.initState();
    _scoreAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 320))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _scoreAnim.reset();
      });
  }

  @override
  void dispose() {
    _scoreAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final score = game.score;

    if (score != _lastScore) {
      _lastScore = score;
      _scoreAnim.forward(from: 0);
    }

    if (game.levelUpTriggered && !_showLevelUp) {
      _showLevelUp = true;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showLevelUp = false);
        game.levelUpTriggered = false;
      });
    }

    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // â”€â”€ Score â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              top: 45,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: _scoreAnim,
                  builder: (_, __) {
                    final bounce = _scoreAnim.isAnimating
                        ? sin(_scoreAnim.value * pi) * 6
                        : 0.0;
                    return Transform.translate(
                      offset: Offset(0, -bounce),
                      child: Text('$score', style: _pixelStyle(size: 44)),
                    );
                  },
                ),
              ),
            ),

            // â”€â”€ Level badge â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              top: 52,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(game.levelManager.current.emoji,
                        style: const TextStyle(fontSize: 14, inherit: false)),
                    const SizedBox(width: 4),
                    Text(game.levelManager.current.name,
                        style: _labelStyle(size: 11)),
                  ],
                ),
              ),
            ),

            // â”€â”€ Coins badge â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              top: 52,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('ðŸª™', style: TextStyle(fontSize: 13, inherit: false)),
                    const SizedBox(width: 4),
                    Text('${game.rewardManager.totalCoins}',
                        style: _labelStyle(size: 12)),
                  ],
                ),
              ),
            ),

            // â”€â”€ Level-up banner â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            if (_showLevelUp)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: _LevelUpBanner(
                    emoji: game.levelUpEmoji,
                    name: game.levelUpName,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LevelUpBanner extends StatefulWidget {
  final String emoji;
  final String name;
  const _LevelUpBanner({required this.emoji, required this.name});

  @override
  State<_LevelUpBanner> createState() => _LevelUpBannerState();
}

class _LevelUpBannerState extends State<_LevelUpBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scale = Tween(begin: 0.4, end: 1.0)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_ctrl);
    _fade = Tween(begin: 0.0, end: 1.0)
        .chain(CurveTween(curve: Curves.easeIn))
        .animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.5)));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)]),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [BoxShadow(color: Colors.orange, blurRadius: 20)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.emoji,
                  style: const TextStyle(fontSize: 18, inherit: false)),
              const SizedBox(width: 8),
              Text('${widget.name} Unlocked!',
                  style: _labelStyle(size: 15, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// MENU OVERLAY
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class MenuOverlay extends StatefulWidget {
  final FlappyBirdGame game;
  const MenuOverlay({super.key, required this.game});

  @override
  State<MenuOverlay> createState() => _MenuOverlayState();
}

class _MenuOverlayState extends State<MenuOverlay> with TickerProviderStateMixin {
  bool _showSettings = false;
  bool _showAchievements = false;

  late AnimationController _floatCtrl;
  late AnimationController _titleCtrl;
  late Animation<double> _floatAnim;
  late Animation<double> _titleAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _titleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _floatAnim = Tween(begin: -8.0, end: 8.0)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_floatCtrl);
    _titleAnim = Tween(begin: 0.0, end: 1.0)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_titleCtrl);
    _titleCtrl.forward();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSettings) {
      return SettingsOverlay(
          game: widget.game, onClose: () => setState(() => _showSettings = false));
    }
    if (_showAchievements) {
      return AchievementsOverlay(
          game: widget.game, onClose: () => setState(() => _showAchievements = false));
    }

    return GestureDetector(
      onTap: widget.game.startGame,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            // â”€â”€ Centre content â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated bird silhouette
                  AnimatedBuilder(
                    animation: _floatAnim,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(0, _floatAnim.value),
                      child: const Text('🐦',
                          style: TextStyle(fontSize: 72, inherit: false)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  ScaleTransition(
                    scale: _titleAnim,
                    child: ShaderMask(
                      shaderCallback: (r) => const LinearGradient(
                        colors: [Color(0xFFFFD54F), Color(0xFFFFFFFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(r),
                      child: Text('FLAPPY\nBIRD',
                          textAlign: TextAlign.center,
                          style: _pixelStyle(size: 34, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // High score
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('ðŸ†', style: TextStyle(fontSize: 18, inherit: false)),
                        const SizedBox(width: 8),
                        Text('Best: ${widget.game.highScore}',
                            style: _labelStyle(size: 17)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Coins
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('ðŸª™', style: TextStyle(fontSize: 18, inherit: false)),
                        const SizedBox(width: 8),
                        Text('${widget.game.rewardManager.totalCoins} Coins',
                            style: _labelStyle(size: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Tap to start pulse
                  _PulsingText(text: 'â–¶  TAP TO START'),
                ],
              ),
            ),

            // â”€â”€ Top-right buttons â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Positioned(
              top: 44,
              right: 16,
              child: Column(children: [
                _IconBtn(
                  icon: Icons.settings_rounded,
                  onTap: () => setState(() => _showSettings = true),
                ),
                const SizedBox(height: 10),
                _IconBtn(
                  icon: Icons.emoji_events_rounded,
                  onTap: () => setState(() => _showAchievements = true),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingText extends StatefulWidget {
  final String text;
  const _PulsingText({required this.text});

  @override
  State<_PulsingText> createState() => _PulsingTextState();
}

class _PulsingTextState extends State<_PulsingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_ctrl),
      child: Text(widget.text, style: _pixelStyle(size: 13)),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.38),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// GAME-OVER OVERLAY
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class GameOverOverlay extends StatefulWidget {
  final FlappyBirdGame game;
  const GameOverOverlay({super.key, required this.game});

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _slideAnim = Tween(begin: const Offset(0, -1.2), end: Offset.zero)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_slideCtrl);
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final medal = game.rewardManager.medalForScore(game.score);
    final isNew = game.score >= game.highScore && game.score > 0;

    return GestureDetector(
      onTap: game.restartGame,
      child: Material(
        color: Colors.black.withOpacity(0.55),
        child: Center(
          child: SlideTransition(
            position: _slideAnim,
            child: Container(
              width: 320,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              decoration: _cardDecoration(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text('GAME OVER', style: _pixelStyle(size: 18, color: const Color(0xFFD32F2F))),
                  const SizedBox(height: 16),

                  // Medal
                  if (medal != Medal.none) ...[
                    _MedalWidget(medal: medal, animate: true),
                    const SizedBox(height: 12),
                  ],

                  // New high score tag
                  if (isNew) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFFB300), Color(0xFFFF6F00)]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🏆',
                              style: TextStyle(fontSize: 16, inherit: false)),
                          const SizedBox(width: 6),
                          Text('NEW BEST!',
                              style: _pixelStyle(size: 11, color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Score card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(children: [
                      _ScoreRow(label: 'SCORE', value: '${game.score}', big: true),
                      const Divider(height: 18),
                      _ScoreRow(label: 'BEST', value: '${game.highScore}'),
                      const SizedBox(height: 4),
                      _ScoreRow(
                        label: 'COINS EARNED',
                        value: '+${game.score} ðŸª™',
                        color: const Color(0xFFFFB300),
                      ),
                      const SizedBox(height: 4),
                      _ScoreRow(
                        label: 'TOTAL COINS',
                        value: '${game.rewardManager.totalCoins} ðŸª™',
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),

                  // Newly unlocked achievements
                  if (game.newAchievements.isNotEmpty) ...[
                    _AchievementUnlockBar(game: game),
                    const SizedBox(height: 14),
                  ],

                  // Restart button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: game.restartGame,
                      icon: const Icon(Icons.replay_rounded),
                      label: Text('PLAY AGAIN', style: _pixelStyle(size: 11, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('or tap anywhere to restart',
                      style: _labelStyle(size: 11, color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final bool big;
  final Color? color;
  const _ScoreRow({required this.label, required this.value, this.big = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.nunito(
                fontSize: big ? 15 : 13,
                fontWeight: FontWeight.w700,
                color: Colors.black54)),
        Text(value,
            style: GoogleFonts.pressStart2p(
                fontSize: big ? 18 : 13,
                color: color ?? (big ? Colors.black87 : Colors.black54))),
      ],
    );
  }
}

class _AchievementUnlockBar extends StatelessWidget {
  final FlappyBirdGame game;
  const _AchievementUnlockBar({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFB300), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('🎉', style: TextStyle(fontSize: 14, inherit: false)),
            const SizedBox(width: 6),
            Text('Achievement Unlocked!',
                style: _labelStyle(size: 12, color: const Color(0xFFE65100))),
          ]),
          const SizedBox(height: 6),
          ...game.newAchievements.map((id) {
            final ach = game.rewardManager.achievementById(id);
            if (ach == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(children: [
                Text(ach.emoji,
                    style: const TextStyle(fontSize: 14, inherit: false)),
                const SizedBox(width: 6),
                Text(ach.title,
                    style: _labelStyle(size: 12, color: Colors.black87)),
              ]),
            );
          }),
        ],
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// MEDAL WIDGET
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _MedalWidget extends StatefulWidget {
  final Medal medal;
  final bool animate;
  const _MedalWidget({required this.medal, this.animate = false});

  @override
  State<_MedalWidget> createState() => _MedalWidgetState();
}

class _MedalWidgetState extends State<_MedalWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _spin;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _spin = Tween(begin: -0.3, end: 0.0)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_ctrl);
    _scale = Tween(begin: 0.0, end: 1.0)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_ctrl);
    if (widget.animate) _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.scale(
        scale: widget.animate ? _scale.value : 1.0,
        child: Transform.rotate(
          angle: widget.animate ? _spin.value : 0,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                Colors.white,
                widget.medal.color,
                widget.medal.color.withOpacity(0.6),
              ]),
              boxShadow: [
                BoxShadow(
                    color: widget.medal.color.withOpacity(0.6),
                    blurRadius: 16,
                    spreadRadius: 2),
              ],
            ),
            child: Center(
              child: Text(widget.medal.emoji,
                  style: const TextStyle(fontSize: 40, inherit: false)),
            ),
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// SETTINGS OVERLAY
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class SettingsOverlay extends StatefulWidget {
  final FlappyBirdGame game;
  final VoidCallback onClose;
  const SettingsOverlay({super.key, required this.game, required this.onClose});

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay> {
  late bool soundEnabled;
  late bool musicEnabled;

  @override
  void initState() {
    super.initState();
    soundEnabled = widget.game.settingsManager.soundEnabled;
    musicEnabled = widget.game.settingsManager.musicEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SETTINGS', style: _pixelStyle(size: 14, color: Colors.black87)),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.black54,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ToggleTile(
                icon: soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                label: 'Sound Effects',
                value: soundEnabled,
                onChanged: (v) async {
                  setState(() => soundEnabled = v);
                  await widget.game.settingsManager.saveSoundEnabled(v);
                },
              ),
              const SizedBox(height: 12),
              _ToggleTile(
                icon: musicEnabled ? Icons.music_note_rounded : Icons.music_off_rounded,
                label: 'Background Music',
                value: musicEnabled,
                onChanged: (v) async {
                  setState(() => musicEnabled = v);
                  await widget.game.settingsManager.saveMusicEnabled(v);
                  if (!v) widget.game.audioManager.stopBackgroundMusic();
                },
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                'Games played: ${widget.game.rewardManager.totalGames}',
                style: _labelStyle(size: 13, color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Text(
                'Difficulty increases by level every 10pts',
                style: _labelStyle(size: 11, color: Colors.black38),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Icon(icon, size: 24, color: Colors.black54),
            const SizedBox(width: 10),
            Text(label, style: _labelStyle(size: 14, color: Colors.black87)),
          ]),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF43A047),
            activeTrackColor: const Color(0xFF81C784),
          ),
        ],
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// ACHIEVEMENTS OVERLAY
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class AchievementsOverlay extends StatelessWidget {
  final FlappyBirdGame game;
  final VoidCallback onClose;
  const AchievementsOverlay({super.key, required this.game, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final rm = game.rewardManager;

    return Material(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ACHIEVEMENTS', style: _pixelStyle(size: 12, color: Colors.black87)),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.black54,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${rm.unlockedCount} / ${rm.achievements.length} unlocked',
                style: _labelStyle(size: 12, color: Colors.black45),
              ),
              const SizedBox(height: 16),
              ...rm.achievements.map(
                (ach) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _AchievementTile(achievement: ach),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final Achievement achievement;
  const _AchievementTile({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: unlocked ? const Color(0xFFF1F8E9) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: unlocked ? const Color(0xFF66BB6A) : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Text(
            unlocked ? achievement.emoji : 'ðŸ”’',
            style: TextStyle(
                fontSize: 26, inherit: false, color: unlocked ? null : Colors.transparent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: _labelStyle(
                      size: 13,
                      color: unlocked ? Colors.black87 : Colors.black38),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked
                      ? achievement.description
                      : 'Score ${achievement.scoreRequired} to unlock',
                  style: _labelStyle(
                      size: 11,
                      color: unlocked ? Colors.black45 : Colors.black26),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFF43A047), size: 20),
        ],
      ),
    );
  }
}

