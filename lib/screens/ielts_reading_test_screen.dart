import 'package:flutter/material.dart';
import 'dart:async';
import '../l10n/app_localizations.dart';
import '../data/ielts_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class IeltsReadingTestScreen extends StatefulWidget {
  const IeltsReadingTestScreen({super.key});
  @override
  State<IeltsReadingTestScreen> createState() => _IeltsReadingTestScreenState();
}

class _IeltsReadingTestScreenState extends State<IeltsReadingTestScreen>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _blue = Color(0xFF1565C0);
  static const _green = Color(0xFF0D9B5C);
  static const _red = Color(0xFFDC2626);

  bool _started = false, _showPassage = true;
  int _currentPassage = 0, _timeLeft = 3600;
  Timer? _timer;
  final Map<int, String> _answers = {};
  final Map<int, TextEditingController> _fillControllers = {};
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging)
        setState(() => _currentPassage = _tabController.index);
    });
    for (final p in allIeltsPassages) {
      for (final q in p.questions) {
        if (q.type == 'fill_blank')
          _fillControllers[q.id] = TextEditingController();
      }
    }
  }

  void _start() {
    setState(() => _started = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0)
        setState(() => _timeLeft--);
      else {
        t.cancel();
        _submit();
      }
    });
  }

  void _answer(int id, String a) => setState(() => _answers[id] = a);
  int get _answered => _answers.length;
  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  void _submit() {
    _timer?.cancel();
    int correct = 0;
    for (final p in allIeltsPassages) {
      for (final q in p.questions) {
        final a = _answers[q.id];
        if (a == null) continue;
        if (q.type == 'fill_blank') {
          if (a.trim().toLowerCase() == q.correctAnswer.trim().toLowerCase())
            correct++;
        } else {
          if (a == q.correctAnswer) correct++;
        }
      }
    }
    GameService().addXP(correct * 5);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamResultScreen(
          title: 'IELTS Reading Test',
          score: correct,
          total: 45,
          timeSpent: 3600 - _timeLeft,
          examType: 'ielts_reading',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    for (final c in _fillControllers.values) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!_started) return _buildStart(t);
    final passage = allIeltsPassages[_currentPassage];
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: () => _exitDialog(t),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: _timeLeft < 300 ? _red : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              _fmt(_timeLeft),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _timeLeft < 300 ? _red : Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_answered/45',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _green,
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _blue,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          tabs: List.generate(3, (i) => Tab(text: '${t.passage} ${i + 1}')),
        ),
      ),
      body: Column(
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  _toggle(
                    t.passageText,
                    _showPassage,
                    () => setState(() => _showPassage = true),
                  ),
                  _toggle(
                    t.questions,
                    !_showPassage,
                    () => setState(() => _showPassage = false),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _showPassage
                ? _passageView(passage)
                : _questionsView(passage, t),
          ),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _submitDialog(t),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    '${t.submitExam} ($_answered/45)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? _blue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : Colors.white38,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _passageView(IeltsPassage p) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _blue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                p.topic,
                style: const TextStyle(
                  fontSize: 12,
                  color: _blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              p.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              p.passage.trim(),
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.8),
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionsView(IeltsPassage p, AppLocalizations t) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: p.questions.length,
      itemBuilder: (_, i) => _questionCard(p.questions[i], t),
    );
  }

  Widget _questionCard(IeltsQuestion q, AppLocalizations t) {
    final ua = _answers[q.id];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ua != null ? _green.withValues(alpha: 0.4) : _border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _badge(_typeLabel(q.type), _typeColor(q.type)),
                const SizedBox(width: 6),
                _badge(
                  q.difficulty == 'hard' ? t.hard : t.medium,
                  q.difficulty == 'hard' ? _red : const Color(0xFFFF6B00),
                ),
                const Spacer(),
                Text(
                  'Q${q.id}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              q.questionText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            if (q.type == 'true_false_ng' || q.type == 'mcq')
              ...q.options!.map((opt) {
                final key = q.type == 'mcq' ? opt.substring(0, 1) : opt;
                final sel = ua == key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _answer(q.id, key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? _blue.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? _blue : _border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sel
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: sel ? _blue : Colors.white24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              opt,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            if (q.type == 'fill_blank')
              TextField(
                controller: _fillControllers[q.id],
                onChanged: (v) => _answer(q.id, v),
                textDirection: TextDirection.ltr,
                enableSuggestions: false,
                autocorrect: false,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: t.writeAnswerHere,
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _blue),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
    ),
  );
  Color _typeColor(String t) {
    switch (t) {
      case 'true_false_ng':
        return _red;
      case 'mcq':
        return _blue;
      case 'fill_blank':
        return _green;
      default:
        return Colors.grey;
    }
  }

  String _typeLabel(String t) {
    switch (t) {
      case 'true_false_ng':
        return 'T / F / NG';
      case 'mcq':
        return 'MCQ';
      case 'fill_blank':
        return 'Fill Blank';
      default:
        return t;
    }
  }

  Widget _buildStart(AppLocalizations t) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_blue, Color(0xFF0D47A1)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _blue.withValues(alpha: 0.4),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'IELTS Reading Test',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.ieltsReading,
                  style: const TextStyle(
                    fontSize: 18,
                    color: _blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      _info(Icons.article_outlined, t.readingPassages),
                      _info(Icons.help_outline, t.fortyFiveQuestions),
                      _info(Icons.timer_outlined, t.sixtyMinutes),
                      _info(Icons.trending_up, t.difficultyMedHard),
                      Divider(color: _border),
                      _info(Icons.lightbulb_outline, t.canSwitchTextQ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _start,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      t.startTestBook,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _info(IconData ic, String txt) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(ic, size: 20, color: _blue),
        const SizedBox(width: 12),
        Text(txt, style: const TextStyle(fontSize: 14, color: Colors.white)),
      ],
    ),
  );

  void _exitDialog(AppLocalizations t) =>
      _dialog(t.exitExam, t.loseAllAnswers, () {
        _timer?.cancel();
        Navigator.of(context).pop();
      }, t);

  void _submitDialog(AppLocalizations t) => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.submitExamQ,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          '${t.answeredOf(_answered.toString(), '45')}\n${t.areYouSure}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.review, style: const TextStyle(color: _blue)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submit();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              t.submit,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _dialog(
    String title,
    String msg,
    VoidCallback onExit,
    AppLocalizations t,
  ) => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          msg,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.continueBtn, style: const TextStyle(color: _blue)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onExit();
            },
            child: Text(t.leave, style: const TextStyle(color: _red)),
          ),
        ],
      ),
    ),
  );
}
