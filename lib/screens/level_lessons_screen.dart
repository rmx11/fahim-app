import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'lesson_detail_screen.dart';

class LevelLessonsScreen extends StatefulWidget {
  final String level;
  final String title;
  final String subtitle;
  final Color color;

  const LevelLessonsScreen({
    super.key,
    required this.level,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  State<LevelLessonsScreen> createState() => _LevelLessonsScreenState();
}

class _LevelLessonsScreenState extends State<LevelLessonsScreen> with TickerProviderStateMixin {
  final GameService _gameService = GameService();
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  int _getCompletedCount() {
    final lessons = LessonData.lessonsForLevel(widget.level);
    int c = 0;
    for (var l in lessons) {
      if (_gameService.isLessonCompleted(l.id)) c++;
    }
    return c;
  }

  double _getProgress() {
    final lessons = LessonData.lessonsForLevel(widget.level);
    if (lessons.isEmpty) return 0;
    return _getCompletedCount() / lessons.length;
  }

  bool _isLevelCompleted() {
    final lessons = LessonData.lessonsForLevel(widget.level);
    for (var l in lessons) {
      if (!_gameService.isLessonCompleted(l.id)) return false;
    }
    return lessons.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final lessons = LessonData.lessonsForLevel(widget.level);
    final progress = _getProgress();
    final completedCount = _getCompletedCount();
    final isLevelDone = _isLevelCompleted();

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──
            Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 8),
              decoration: const BoxDecoration(
                color: Color(0xFF0F1829),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(widget.level, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: widget.color)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$completedCount/${lessons.length}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: widget.color)),
                  ),
                ],
              ),
            ),

            // ── Content ──
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // ── Progress Ring ──
                    _buildProgressRing(progress, completedCount, lessons.length),
                    const SizedBox(height: 28),

                    // ── Path ──
                    _buildPath(lessons),
                    const SizedBox(height: 12),

                    // ── Test ──
                    _buildLevelTest(isLevelDone),
                    const SizedBox(height: 20),

                    if (isLevelDone) _buildDoneMessage(),

                    // ── Next Section — always visible ──
                    _buildNextSection(isLevelDone),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  PROGRESS RING
  // ═══════════════════════════════════════════════════════
  Widget _buildProgressRing(double progress, int completed, int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [widget.color.withValues(alpha: 0.12), widget.color.withValues(alpha: 0.04)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: widget.color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Ring
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              children: [
                // Background circle
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 6,
                    color: widget.color.withValues(alpha: 0.1),
                  ),
                ),
                // Progress circle
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    color: widget.color,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                // Percentage
                Center(
                  child: Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: widget.color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.subtitle,
                  style: TextStyle(fontSize: 13, color: widget.color.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed من $total درس مكتمل',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  progress == 0
                      ? 'ابدأ أول درس!'
                      : progress < 1
                      ? 'واصل التعلم! باقي ${total - completed} دروس'
                      : 'أكملت كل الدروس! 🎉',
                  style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.4)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  PATH
  // ═══════════════════════════════════════════════════════
  Widget _buildPath(List<dynamic> lessons) {
    List<Widget> rows = [];

    for (int i = 0; i < lessons.length; i++) {
      final lesson = lessons[i];
      final isCompleted = _gameService.isLessonCompleted(lesson.id);
      bool isNext = false;
      if (!isCompleted) {
        isNext = (i == 0) || _gameService.isLessonCompleted(lessons[i - 1].id);
      }
      final isLocked = !isCompleted && !isNext;

      // Smooth wave alignment
      double alignment = math.sin((i * math.pi) / 2.5) * 0.35;

      // Connector
      if (i > 0) rows.add(_buildConnector(isCompleted || isNext));

      // Falcon
      if (i == 3) rows.add(_buildFalcon('كمّل! أنت مبدع 🦅'));
      if (i == 7) rows.add(_buildFalcon('شوي كمان وتخلص! 💪'));

      // Node
      rows.add(
        Align(
          alignment: Alignment(alignment, 0),
          child: _buildNode(lesson, isCompleted, isNext, isLocked, i + 1),
        ),
      );
    }

    return Column(children: rows);
  }

  // ═══════════════════════════════════════════════════════
  //  NODE
  // ═══════════════════════════════════════════════════════
  Widget _buildNode(dynamic lesson, bool isCompleted, bool isNext, bool isLocked, int num) {
    final size = isNext ? 78.0 : 66.0;

    return GestureDetector(
      onTap: isLocked
          ? null
          : () async {
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => LessonDetailScreen(lesson: lesson),
        ));
        setState(() {});
      },
      child: Column(
        children: [
          // Glow animation for next
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              final glowSize = isNext ? 6.0 + (_glowController.value * 6) : 0.0;
              return Container(
                width: size + glowSize,
                height: size + glowSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (isNext)
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.15 + _glowController.value * 0.15),
                        blurRadius: 16 + _glowController.value * 8,
                        spreadRadius: _glowController.value * 4,
                      ),
                  ],
                ),
                child: Center(child: child),
              );
            },
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                gradient: isCompleted
                    ? LinearGradient(colors: [widget.color, widget.color.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: isCompleted ? null : isNext ? widget.color.withValues(alpha: 0.08) : const Color(0xFF111827),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? widget.color : isNext ? widget.color : const Color(0xFF1F2937),
                  width: isNext ? 2.5 : 1.5,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
                    : isLocked
                    ? Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: 0.1), size: 18)
                    : Text(lesson.emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Number + badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$num',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isCompleted ? widget.color : isNext ? Colors.white : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              if (isNext) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('${lesson.totalQuestions} سؤال', style: TextStyle(fontSize: 9, color: widget.color, fontWeight: FontWeight.w600)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  CONNECTOR
  // ═══════════════════════════════════════════════════════
  Widget _buildConnector(bool active) {
    return SizedBox(
      height: 22,
      child: Center(
        child: Container(
          width: 2,
          height: 22,
          decoration: BoxDecoration(
            color: active ? widget.color.withValues(alpha: 0.3) : const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  FALCON
  // ═══════════════════════════════════════════════════════
  Widget _buildFalcon(String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.12)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🦅', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Text(msg, style: const TextStyle(fontSize: 13, color: Color(0xFFFFB800), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  LEVEL TEST
  // ═══════════════════════════════════════════════════════
  Widget _buildLevelTest(bool done) {
    return Column(
      children: [
        _buildConnector(done),
        GestureDetector(
          onTap: done ? () {} : null,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: done
                  ? LinearGradient(colors: [widget.color, widget.color.withValues(alpha: 0.6)])
                  : null,
              color: done ? null : const Color(0xFF111827),
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? const Color(0xFFFFB800) : const Color(0xFF1F2937),
                width: done ? 3 : 1.5,
              ),
              boxShadow: [
                if (done) BoxShadow(color: const Color(0xFFFFB800).withValues(alpha: 0.2), blurRadius: 16, spreadRadius: 2),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(done ? '🏆' : '🔒', style: const TextStyle(fontSize: 26)),
                Text('اختبار', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: done ? Colors.white : const Color(0xFF374151))),
              ],
            ),
          ),
        ),
        if (!done) ...[
          const SizedBox(height: 4),
          Text('أكمل كل الدروس أولاً', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.15))),
        ],
      ],
    );
  }

  Widget _buildDoneMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 8),
          Text('أكملت ${widget.title}!', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //  NEXT SECTION — Duolingo style
  // ═══════════════════════════════════════════════════════

  static const _nextLevelInfo = {
    'A1': {'next': 'A2', 'title': 'القسم 2', 'subtitle': 'الأساسي', 'desc': 'تعلّم جمل وعبارات للحياة اليومية', 'color': Color(0xFF1565C0)},
    'A2': {'next': 'B1', 'title': 'القسم 3', 'subtitle': 'المتوسط', 'desc': 'محادثات متقدمة وقواعد أكثر', 'color': Color(0xFF7B1FA2)},
  };

  Widget _buildNextSection(bool isUnlocked) {
    final info = _nextLevelInfo[widget.level];

    // Last level — no next
    if (info == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFB800).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.12)),
          ),
          child: Column(
            children: [
              Text(isUnlocked ? '🏆' : '🔒', style: const TextStyle(fontSize: 50)),
              const SizedBox(height: 12),
              Text(
                isUnlocked ? 'أكملت كل المستويات!' : 'أكمل هذا المستوى لتصبح بطل!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: isUnlocked ? 0.8 : 0.25)),
              ),
            ],
          ),
        ),
      );
    }

    final nextLevel = info['next'] as String;
    final title = info['title'] as String;
    final subtitle = info['subtitle'] as String;
    final desc = info['desc'] as String;
    final color = info['color'] as Color;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          // Divider
          Container(width: double.infinity, height: 1, color: Colors.white.withValues(alpha: 0.06)),
          const SizedBox(height: 24),

          // "التالي" badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('التالي', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.35))),
          ),
          const SizedBox(height: 16),

          // Lock + Section name
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isUnlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                size: 20,
                color: isUnlocked ? color : Colors.white.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 8),
              Text(
                '$title — $nextLevel',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isUnlocked ? Colors.white : Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: isUnlocked ? 0.4 : 0.15))),
          const SizedBox(height: 12),
          Text(desc, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: isUnlocked ? 0.3 : 0.12))),
          const SizedBox(height: 24),

          // Button
          GestureDetector(
            onTap: isUnlocked
                ? () {
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => LevelLessonsScreen(
                  level: nextLevel,
                  title: 'المستوى ${nextLevel == "A2" ? "الثاني" : "الثالث"}',
                  subtitle: subtitle,
                  color: color,
                ),
              ));
            }
                : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isUnlocked ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUnlocked ? color.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Text(
                isUnlocked ? 'القفز إلى هنا؟' : 'أكمل القسم الحالي للفتح 🔒',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isUnlocked ? Colors.white : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
