import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../l10n/app_localizations.dart';
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'lesson_detail_screen.dart';

class LevelLessonsScreen extends StatefulWidget {
  final String level, title, subtitle;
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

class _LevelLessonsScreenState extends State<LevelLessonsScreen>
    with TickerProviderStateMixin {
  final GameService _gs = GameService();
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  int _completedCount() {
    int c = 0;
    for (var l in LessonData.lessonsForLevel(widget.level))
      if (_gs.isLessonCompleted(l.id)) c++;
    return c;
  }

  double _progress() {
    final ls = LessonData.lessonsForLevel(widget.level);
    return ls.isEmpty ? 0 : _completedCount() / ls.length;
  }

  bool _isDone() {
    for (var l in LessonData.lessonsForLevel(widget.level))
      if (!_gs.isLessonCompleted(l.id)) return false;
    return LessonData.lessonsForLevel(widget.level).isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lessons = LessonData.lessonsForLevel(widget.level);
    final progress = _progress();
    final cc = _completedCount();
    final done = _isDone();

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 8),
              decoration: const BoxDecoration(color: Color(0xFF0F1829)),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.level,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: widget.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$cc/${lessons.length}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: widget.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildRing(progress, cc, lessons.length, t),
                    const SizedBox(height: 28),
                    _buildPath(lessons, t),
                    const SizedBox(height: 12),
                    _buildLevelTest(done, t),
                    const SizedBox(height: 20),
                    if (done) _buildDoneMsg(t),
                    _buildNextSection(done, t),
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

  Widget _buildRing(double p, int done, int total, AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.color.withValues(alpha: 0.12),
            widget.color.withValues(alpha: 0.04),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: widget.color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 6,
                    color: widget.color.withValues(alpha: 0.1),
                  ),
                ),
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: p,
                    strokeWidth: 6,
                    color: widget.color,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Center(
                  child: Text(
                    '${(p * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: widget.color,
                    ),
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
                  style: TextStyle(
                    fontSize: 13,
                    color: widget.color.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.lessonsCompleteOf(done.toString(), total.toString()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p == 0
                      ? t.startFirstLesson
                      : p < 1
                      ? t.remainingLessons((total - done).toString())
                      : t.completedAllLessons,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPath(List<dynamic> lessons, AppLocalizations t) {
    List<Widget> rows = [];
    for (int i = 0; i < lessons.length; i++) {
      final l = lessons[i];
      final isC = _gs.isLessonCompleted(l.id);
      bool isNext =
          !isC && ((i == 0) || _gs.isLessonCompleted(lessons[i - 1].id));
      final isLocked = !isC && !isNext;
      double align = math.sin((i * math.pi) / 2.5) * 0.35;
      if (i > 0) rows.add(_connector(isC || isNext));
      if (i == 3) rows.add(_falcon('كمّل! أنت مبدع 🦅'));
      if (i == 7) rows.add(_falcon('شوي كمان وتخلص! 💪'));
      rows.add(
        Align(
          alignment: Alignment(align, 0),
          child: _node(l, isC, isNext, isLocked, i + 1, t),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _node(
    dynamic l,
    bool isC,
    bool isNext,
    bool isLocked,
    int num,
    AppLocalizations t,
  ) {
    final size = isNext ? 78.0 : 66.0;
    return GestureDetector(
      onTap: isLocked
          ? null
          : () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LessonDetailScreen(lesson: l),
                ),
              );
              setState(() {});
            },
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _glowController,
            builder: (c, child) {
              final g = isNext ? 6.0 + (_glowController.value * 6) : 0.0;
              return Container(
                width: size + g,
                height: size + g,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (isNext)
                      BoxShadow(
                        color: widget.color.withValues(
                          alpha: 0.15 + _glowController.value * 0.15,
                        ),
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
                gradient: isC
                    ? LinearGradient(
                        colors: [
                          widget.color,
                          widget.color.withValues(alpha: 0.7),
                        ],
                      )
                    : null,
                color: isC
                    ? null
                    : isNext
                    ? widget.color.withValues(alpha: 0.08)
                    : const Color(0xFF111827),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isC
                      ? widget.color
                      : isNext
                      ? widget.color
                      : const Color(0xFF1F2937),
                  width: isNext ? 2.5 : 1.5,
                ),
              ),
              child: Center(
                child: isC
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 26,
                      )
                    : isLocked
                    ? Icon(
                        Icons.lock_rounded,
                        color: Colors.white.withValues(alpha: 0.1),
                        size: 18,
                      )
                    : Text(l.emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$num',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isC
                      ? widget.color
                      : isNext
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              if (isNext) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    t.questionCount(l.totalQuestions.toString()),
                    style: TextStyle(
                      fontSize: 9,
                      color: widget.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _connector(bool active) => SizedBox(
    height: 22,
    child: Center(
      child: Container(
        width: 2,
        height: 22,
        decoration: BoxDecoration(
          color: active
              ? widget.color.withValues(alpha: 0.3)
              : const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    ),
  );

  Widget _falcon(String msg) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFB800).withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🦅', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Text(
            msg,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFFFFB800),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildLevelTest(bool done, AppLocalizations t) {
    return Column(
      children: [
        _connector(done),
        GestureDetector(
          onTap: done ? () {} : null,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: done
                  ? LinearGradient(
                      colors: [
                        widget.color,
                        widget.color.withValues(alpha: 0.6),
                      ],
                    )
                  : null,
              color: done ? null : const Color(0xFF111827),
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? const Color(0xFFFFB800) : const Color(0xFF1F2937),
                width: done ? 3 : 1.5,
              ),
              boxShadow: [
                if (done)
                  BoxShadow(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.2),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(done ? '🏆' : '🔒', style: const TextStyle(fontSize: 26)),
                Text(
                  t.test,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: done ? Colors.white : const Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!done) ...[
          const SizedBox(height: 4),
          Text(
            t.completeAllFirst,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDoneMsg(AppLocalizations t) => Container(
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
        Text(
          t.completedLevelTitle(widget.title),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );

  Widget _buildNextSection(bool unlocked, AppLocalizations t) {
    final Map<String, Map<String, dynamic>> info = {
      'A1': {
        'next': 'A2',
        'title': t.section2,
        'subtitle': t.basic,
        'desc': t.learnDailySentences,
        'color': const Color(0xFF1565C0),
      },
      'A2': {
        'next': 'B1',
        'title': t.section3,
        'subtitle': t.intermediate,
        'desc': t.advancedConversations,
        'color': const Color(0xFF7B1FA2),
      },
    };
    final i = info[widget.level];
    if (i == null)
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFB800).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFFFB800).withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            children: [
              Text(
                unlocked ? '🏆' : '🔒',
                style: const TextStyle(fontSize: 50),
              ),
              const SizedBox(height: 12),
              Text(
                unlocked ? t.completedAllLevelsMsg : t.completeToBeChamp,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withValues(alpha: unlocked ? 0.8 : 0.25),
                ),
              ),
            ],
          ),
        ),
      );

    final nl = i['next'] as String;
    final ti = i['title'] as String;
    final sub = i['subtitle'] as String;
    final desc = i['desc'] as String;
    final color = i['color'] as Color;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 1,
            color: Colors.white.withValues(alpha: 0.06),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              t.nextLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                size: 20,
                color: unlocked ? color : Colors.white.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 8),
              Text(
                '$ti — $nl',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: unlocked
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: unlocked ? 0.4 : 0.15),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: unlocked ? 0.3 : 0.12),
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: unlocked
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LevelLessonsScreen(
                          level: nl,
                          title: t.levelLabel(nl),
                          subtitle: sub,
                          color: color,
                        ),
                      ),
                    );
                  }
                : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: unlocked
                    ? color.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: unlocked
                      ? color.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Text(
                unlocked ? t.jumpHere : t.completeCurrentToUnlock,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: unlocked
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
