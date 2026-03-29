// ============================================================
// Fahim App — Exam Result Screen
// Location: lib/screens/exam_result_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'dart:math';

class ExamResultScreen extends StatefulWidget {
  final String title;
  final int score;
  final int total;
  final int timeSpent;
  final String examType; // 'daily', 'quick', 'ielts_reading', 'ielts_listening'

  const ExamResultScreen({
    super.key,
    required this.title,
    required this.score,
    required this.total,
    required this.timeSpent,
    required this.examType,
  });

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _orange = Color(0xFFFF6B00);
  static const _yellow = Color(0xFFFFB800);
  static const _blue = Color(0xFF1565C0);
  static const _red = Color(0xFFDC2626);

  late AnimationController _animController;
  late Animation<double> _scoreAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _scoreAnim = Tween<double>(
      begin: 0, end: widget.score / widget.total,
    ).animate(CurvedAnimation(
        parent: _animController, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  double get pct => (widget.score / widget.total) * 100;

  String get _grade {
    if (pct >= 90) return 'ممتاز';
    if (pct >= 75) return 'جيد جداً';
    if (pct >= 60) return 'جيد';
    if (pct >= 50) return 'مقبول';
    return 'يحتاج تحسين';
  }

  String get _emoji {
    if (pct >= 90) return '🏆';
    if (pct >= 75) return '🌟';
    if (pct >= 60) return '👍';
    if (pct >= 50) return '💪';
    return '📚';
  }

  Color get _gradeColor {
    if (pct >= 90) return _yellow;
    if (pct >= 75) return _green;
    if (pct >= 60) return _blue;
    if (pct >= 50) return _orange;
    return _red;
  }

  double get _ieltsBand {
    if (widget.examType == 'ielts_reading') {
      final c = widget.score;
      if (c >= 40) return 9.0;
      if (c >= 37) return 8.5;
      if (c >= 35) return 8.0;
      if (c >= 33) return 7.5;
      if (c >= 30) return 7.0;
      if (c >= 27) return 6.5;
      if (c >= 23) return 6.0;
      if (c >= 19) return 5.5;
      if (c >= 15) return 5.0;
      if (c >= 12) return 4.5;
      if (c >= 9) return 4.0;
      return 3.5;
    } else if (widget.examType == 'ielts_listening') {
      final c = widget.score;
      if (c >= 54) return 9.0;
      if (c >= 50) return 8.5;
      if (c >= 47) return 8.0;
      if (c >= 43) return 7.5;
      if (c >= 40) return 7.0;
      if (c >= 36) return 6.5;
      if (c >= 30) return 6.0;
      if (c >= 24) return 5.5;
      if (c >= 18) return 5.0;
      if (c >= 14) return 4.5;
      if (c >= 10) return 4.0;
      return 3.5;
    }
    return 0;
  }

  String _fmtTime(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return m > 0 ? '${m}د ${sec}ث' : '${sec}ث';
  }

  @override
  Widget build(BuildContext context) {
    final isIelts = widget.examType.startsWith('ielts');

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: Icon(Icons.close,
                        color: Colors.white.withValues(alpha: 0.3)),
                  ),
                ),
                const SizedBox(height: 8),

                // Emoji + Grade
                Text(_emoji, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 12),
                Text(_grade,
                    style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w700,
                        color: _gradeColor)),
                Text(widget.title,
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.35))),

                const SizedBox(height: 32),

                // Score ring
                AnimatedBuilder(
                  animation: _scoreAnim,
                  builder: (_, __) {
                    return SizedBox(
                      width: 180, height: 180,
                      child: CustomPaint(
                        painter: _RingPainter(
                          progress: _scoreAnim.value,
                          color: _gradeColor,
                          bgColor: _border,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(_scoreAnim.value * 100).toInt()}%',
                                style: const TextStyle(
                                    fontSize: 36, fontWeight: FontWeight.w700,
                                    color: Colors.white),
                              ),
                              Text('${widget.score} / ${widget.total}',
                                  style: TextStyle(fontSize: 14,
                                      color: Colors.white.withValues(alpha: 0.4))),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // IELTS Band
                if (isIelts) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [_gradeColor, _gradeColor.withValues(alpha: 0.7)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.school_rounded,
                            color: Colors.white, size: 24),
                        const SizedBox(width: 12),
                        Text('IELTS Band: ${_ieltsBand.toStringAsFixed(1)}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Stats grid
                Row(children: [
                  Expanded(child: _stat(Icons.check_circle_outline,
                      'صحيحة', '${widget.score}', _green)),
                  const SizedBox(width: 12),
                  Expanded(child: _stat(Icons.cancel_outlined,
                      'خاطئة', '${widget.total - widget.score}', _red)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _stat(Icons.timer_outlined,
                      'الوقت', _fmtTime(widget.timeSpent), _blue)),
                  const SizedBox(width: 12),
                  Expanded(child: _stat(Icons.speed_rounded,
                      'المعدل/سؤال',
                      '${(widget.timeSpent / widget.total).toStringAsFixed(0)}ث',
                      _orange)),
                ]),

                const SizedBox(height: 28),

                // Performance message
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _card, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.analytics_outlined, color: _gradeColor, size: 22),
                        const SizedBox(width: 8),
                        const Text('تحليل الأداء',
                            style: TextStyle(fontSize: 16,
                                fontWeight: FontWeight.w700, color: Colors.white)),
                      ]),
                      const SizedBox(height: 12),
                      Text(_performanceMsg(),
                          style: TextStyle(fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.6),
                              height: 1.6)),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity, height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gradeColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.home_rounded,
                        color: Colors.white, size: 20),
                    label: const Text('العودة للرئيسية',
                        style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData ic, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(children: [
        Icon(ic, color: color, size: 24),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                color: Colors.white)),
        Text(label,
            style: TextStyle(fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35))),
      ]),
    );
  }

  String _performanceMsg() {
    if (pct >= 90) return 'أداء رائع! أنت متمكن من المادة بشكل ممتاز. استمر في هذا المستوى وجرّب اختبارات أصعب.';
    if (pct >= 75) return 'أداء جيد جداً! لديك فهم قوي. ركّز على الأسئلة الصعبة لتطوير مستواك أكثر.';
    if (pct >= 60) return 'أداء جيد! لديك أساس متين. راجع الأخطاء وحاول مرة أخرى لتحسين نتيجتك.';
    if (pct >= 50) return 'أداء مقبول. تحتاج لمراجعة بعض المواضيع. جرّب القراءة المكثفة وأعد الاختبار.';
    return 'لا تقلق! كل خبير بدأ من الصفر. راجع المفردات والقواعد الأساسية وحاول مرة أخرى. الممارسة المستمرة هي المفتاح.';
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;

  _RingPainter({required this.progress, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const sw = 12.0;

    canvas.drawCircle(center, radius, Paint()
      ..color = bgColor ..style = PaintingStyle.stroke
      ..strokeWidth = sw ..strokeCap = StrokeCap.round);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, 2 * pi * progress, false,
      Paint()..color = color ..style = PaintingStyle.stroke
        ..strokeWidth = sw ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
