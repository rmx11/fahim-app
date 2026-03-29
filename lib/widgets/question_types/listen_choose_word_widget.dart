import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:math';

// ─────────────────────────────────────────────────────────────
// Listen & Choose Word Widget
// Question Type 1: Auto-plays a word audio, user picks from 4 options
// ─────────────────────────────────────────────────────────────

class ListenChooseWordWidget extends StatefulWidget {
  /// Audio file name WITHOUT extension (e.g. 'L1_hello')
  final String audioFile;

  /// The correct English word (e.g. 'Hello')
  final String correctWord;

  /// All 4 options (including the correct one, already shuffled)
  final List<String> options;

  /// Called when user answers: (selectedWord, isCorrect)
  final void Function(String selected, bool isCorrect) onAnswer;

  const ListenChooseWordWidget({
    super.key,
    required this.audioFile,
    required this.correctWord,
    required this.options,
    required this.onAnswer,
  });

  @override
  State<ListenChooseWordWidget> createState() => _ListenChooseWordWidgetState();
}

class _ListenChooseWordWidgetState extends State<ListenChooseWordWidget>
    with TickerProviderStateMixin {
  final AudioPlayer _wordPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  String? _selected;
  bool _answered = false;
  bool _isPlaying = false;

  // Shake animation for wrong answer
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Scale animation for correct answer
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  // Pulse animation for speaker icon
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // ── Shake (wrong answer) ──
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: 0), weight: 1),
    ]).animate(_shakeController);

    // ── Bounce (correct answer) ──
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeInOut,
    ));

    // ── Pulse (speaker icon while playing) ──
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Auto-play audio
    _playWordAudio();
  }

  @override
  void dispose() {
    _wordPlayer.dispose();
    _sfxPlayer.dispose();
    _shakeController.dispose();
    _bounceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // Audio
  // ─────────────────────────────────────────────

  Future<void> _playWordAudio() async {
    try {
      setState(() => _isPlaying = true);
      await _wordPlayer.setAsset('assets/audio/${widget.audioFile}.wav');
      await _wordPlayer.play();
      _wordPlayer.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) setState(() => _isPlaying = false);
        }
      });
    } catch (e) {
      if (mounted) setState(() => _isPlaying = false);
      debugPrint('Error playing word audio: $e');
    }
  }

  Future<void> _playSfx(String fileName) async {
    try {
      await _sfxPlayer.setAsset('assets/audio/$fileName');
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint('Error playing SFX: $e');
    }
  }

  // ─────────────────────────────────────────────
  // Selection
  // ─────────────────────────────────────────────

  void _onOptionTap(String word) {
    if (_answered) return;

    final isCorrect = word == widget.correctWord;

    setState(() {
      _selected = word;
      _answered = true;
    });

    if (isCorrect) {
      _playSfx('correct.wav');
      _bounceController.forward(from: 0);
      HapticFeedback.lightImpact();
    } else {
      _playSfx('wrong.wav');
      _shakeController.forward(from: 0);
      HapticFeedback.heavyImpact();
    }

    // Notify parent after short delay for animation
    Future.delayed(const Duration(milliseconds: 600), () {
      widget.onAnswer(word, isCorrect);
    });
  }

  // ─────────────────────────────────────────────
  // UI
  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF1B6B4A); // Your app green

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // ── Title ──
          Text(
            'Listen and choose the correct word',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 40),

          // ── Speaker Button ──
          GestureDetector(
            onTap: _answered ? null : _playWordAudio,
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isPlaying ? _pulseAnimation.value : 1.0,
                  child: child,
                );
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(isDark ? 0.2 : 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withOpacity(0.4),
                    width: 3,
                  ),
                ),
                child: Icon(
                  _isPlaying ? Icons.volume_up_rounded : Icons.replay_rounded,
                  size: 52,
                  color: primaryColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Tap to replay hint ──
          Text(
            _isPlaying ? 'Playing...' : 'Tap to replay',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),

          const SizedBox(height: 48),

          // ── 4 Options ──
          Expanded(
            child: AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final option = widget.options[index];
                  return _buildOptionTile(option, isDark, primaryColor);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(String word, bool isDark, Color primaryColor) {
    final isSelected = _selected == word;
    final isCorrectOption = word == widget.correctWord;

    // Determine colors based on state
    Color bgColor;
    Color borderColor;
    Color textColor;

    if (!_answered) {
      // Not answered yet — default state
      bgColor = isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade50;
      borderColor = isDark ? Colors.white12 : Colors.grey.shade300;
      textColor = isDark ? Colors.white : Colors.black87;
    } else if (isCorrectOption) {
      // This is the correct answer — always show green
      bgColor = primaryColor.withOpacity(0.15);
      borderColor = primaryColor;
      textColor = primaryColor;
    } else if (isSelected && !isCorrectOption) {
      // User picked this but it's wrong — show red
      bgColor = Colors.red.withOpacity(0.12);
      borderColor = Colors.red.shade400;
      textColor = Colors.red.shade400;
    } else {
      // Other options after answering — dimmed
      bgColor = isDark ? Colors.white.withOpacity(0.03) : Colors.grey.shade50;
      borderColor = isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200;
      textColor = isDark ? Colors.white24 : Colors.black26;
    }

    Widget tile = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              word,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          if (_answered && isCorrectOption)
            Icon(Icons.check_circle_rounded, color: primaryColor, size: 26),
          if (_answered && isSelected && !isCorrectOption)
            Icon(Icons.cancel_rounded, color: Colors.red.shade400, size: 26),
        ],
      ),
    );

    // Wrap correct answer in bounce animation
    if (_answered && isCorrectOption) {
      tile = AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _bounceAnimation.value,
            child: child,
          );
        },
        child: tile,
      );
    }

    return GestureDetector(
      onTap: () => _onOptionTap(word),
      child: tile,
    );
  }
}
