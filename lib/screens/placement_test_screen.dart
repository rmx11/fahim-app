import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../services/game_service.dart';

class PlacementTestScreen extends StatefulWidget {
  const PlacementTestScreen({super.key});
  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  int _ci = 0, _score = 0, _cw = 0;
  int? _sel;
  bool _ans = false, _isC = false, _fin = false;
  String _lvl = 'A1';
  final GameService _gs = GameService();

  static const _q = [
    {
      'q': 'How _______ you?',
      'options': ['is', 'are', 'am', 'be'],
      'answer': 1,
    },
    {
      'q': 'She is _______ sister.',
      'options': ['I', 'me', 'my', 'mine'],
      'answer': 2,
    },
    {
      'q': 'There are seven _______ in a week.',
      'options': ['months', 'days', 'hours', 'years'],
      'answer': 1,
    },
    {
      'q': 'I _______ from Saudi Arabia.',
      'options': ['is', 'are', 'am', 'be'],
      'answer': 2,
    },
    {
      'q': 'The sky is _______.',
      'options': ['red', 'green', 'blue', 'yellow'],
      'answer': 2,
    },
    {
      'q': 'Can I have a _______ of water?',
      'options': ['cup', 'plate', 'bowl', 'glass'],
      'answer': 3,
    },
    {
      'q': 'Good _______! (at 8 PM)',
      'options': ['morning', 'afternoon', 'evening', 'night'],
      'answer': 2,
    },
    {
      'q': 'I _______ to the gym every Monday.',
      'options': ['go', 'goes', 'going', 'gone'],
      'answer': 0,
    },
    {
      'q': 'She _______ watching TV when I called.',
      'options': ['is', 'was', 'were', 'are'],
      'answer': 1,
    },
    {
      'q': 'This is the _______ movie I have ever seen.',
      'options': ['good', 'better', 'best', 'more good'],
      'answer': 2,
    },
    {
      'q': 'I have _______ finished my homework.',
      'options': ['yet', 'already', 'still', 'since'],
      'answer': 1,
    },
    {
      'q': 'If it rains, I _______ stay home.',
      'options': ['will', 'would', 'can', 'am'],
      'answer': 0,
    },
    {
      'q': 'He is interested _______ learning English.',
      'options': ['on', 'at', 'in', 'for'],
      'answer': 2,
    },
    {
      'q': 'I _______ like coffee, but now I love it.',
      'options': ['don\'t', 'didn\'t', 'wasn\'t', 'haven\'t'],
      'answer': 1,
    },
    {
      'q': 'By the time we arrived, the movie _______ started.',
      'options': ['has', 'had', 'have', 'was'],
      'answer': 1,
    },
    {
      'q': 'I wish I _______ more time to study.',
      'options': ['have', 'had', 'has', 'having'],
      'answer': 1,
    },
    {
      'q': 'The book _______ by millions of people.',
      'options': ['has read', 'has been read', 'is reading', 'was reading'],
      'answer': 1,
    },
    {
      'q': 'He asked me where I _______.',
      'options': ['live', 'lived', 'living', 'lives'],
      'answer': 1,
    },
    {
      'q': 'She would have passed if she _______ harder.',
      'options': ['studies', 'studied', 'had studied', 'study'],
      'answer': 2,
    },
    {
      'q': 'Not only _______ he smart, but also hardworking.',
      'options': ['is', 'was', 'does', 'has'],
      'answer': 0,
    },
  ];

  void _select(int i) {
    if (_ans) return;
    setState(() {
      _sel = i;
      _ans = true;
      _isC = i == _q[_ci]['answer'];
      if (_isC) {
        _score++;
        _cw = 0;
      } else
        _cw++;
    });
  }

  void _next() {
    if (_cw >= 3) {
      _done();
      return;
    }
    if (_ci < _q.length - 1)
      setState(() {
        _ci++;
        _sel = null;
        _ans = false;
        _isC = false;
      });
    else
      _done();
  }

  Future<void> _done() async {
    _lvl = _score >= 11
        ? 'B1'
        : _score >= 5
        ? 'A2'
        : 'A1';
    if (_lvl == 'A2' || _lvl == 'B1')
      for (var i = 1; i <= 10; i++) await _gs.completeLesson('$i');
    if (_lvl == 'B1')
      for (var i = 11; i <= 20; i++) await _gs.completeLesson('$i');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('placementTestTaken', true);
    setState(() => _fin = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return _fin ? _result(t) : _quiz(t);
  }

  Widget _quiz(AppLocalizations t) {
    final q = _q[_ci];
    final p = (_ci + 1) / _q.length;
    String dl;
    Color dc;
    if (_ci < 7) {
      dl = t.easy;
      dc = const Color(0xFF0D9B5C);
    } else if (_ci < 14) {
      dl = t.medium;
      dc = const Color(0xFF1565C0);
    } else {
      dl = t.hard;
      dc = const Color(0xFF7B1FA2);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        centerTitle: true,
        title: Text(
          t.placementTest,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0D9B5C).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('✅ ', style: TextStyle(fontSize: 14)),
                Text(
                  '$_score',
                  style: const TextStyle(
                    color: Color(0xFF0D9B5C),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: p,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: AlwaysStoppedAnimation<Color>(dc),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_ci + 1} / ${_q.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: dc.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      dl,
                      style: TextStyle(
                        fontSize: 11,
                        color: dc,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Text(
                  q['q'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: (q['options'] as List).length,
                  itemBuilder: (_, i) {
                    final opt = (q['options'] as List)[i] as String;
                    final isSel = _sel == i;
                    final isC = i == q['answer'];
                    Color bg, bdr, txt;
                    IconData? icon;
                    if (!_ans) {
                      bg = const Color(0xFF111827);
                      bdr = const Color(0xFF1F2937);
                      txt = Colors.white;
                    } else if (isC) {
                      bg = const Color(0xFF0D9B5C).withValues(alpha: 0.12);
                      bdr = const Color(0xFF0D9B5C);
                      txt = const Color(0xFF0D9B5C);
                      icon = Icons.check_circle_rounded;
                    } else if (isSel) {
                      bg = const Color(0xFFDC2626).withValues(alpha: 0.08);
                      bdr = const Color(0xFFDC2626);
                      txt = const Color(0xFFDC2626);
                      icon = Icons.cancel_rounded;
                    } else {
                      bg = const Color(0xFF111827);
                      bdr = const Color(0xFF1F2937).withValues(alpha: 0.5);
                      txt = Colors.white.withValues(alpha: 0.25);
                    }
                    return GestureDetector(
                      onTap: () => _select(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          border: Border.all(color: bdr, width: 1.5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: icon != null
                                    ? bdr.withValues(alpha: 0.15)
                                    : Colors.white.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: icon != null
                                    ? Icon(icon, color: txt, size: 18)
                                    : Text(
                                        String.fromCharCode(65 + i),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: txt.withValues(alpha: 0.5),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                opt,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: txt,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_ans)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isC
                          ? const Color(0xFF0D9B5C)
                          : const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _cw >= 3 || _ci >= _q.length - 1
                          ? t.showResult
                          : t.nextArrow,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(AppLocalizations t) {
    final pct = (_score / _q.length * 100).round();
    String ln, msg;
    String le;
    Color lc;
    switch (_lvl) {
      case 'A2':
        ln = 'A2 — ${t.aboveBeginner}';
        le = '📖';
        lc = const Color(0xFF1565C0);
        msg = 'عندك أساس! تخطيت A1 وتبدأ من A2';
        break;
      case 'B1':
        ln = 'B1 — ${t.intermediate}';
        le = '🚀';
        lc = const Color(0xFF7B1FA2);
        msg = 'ممتاز! تخطيت A1 و A2 وتبدأ من B1';
        break;
      default:
        ln = 'A1 — ${t.beginnerLevel}';
        le = '🌱';
        lc = const Color(0xFF0D9B5C);
        msg = 'ابدأ من الأول وتعلّم خطوة بخطوة!';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(le, style: const TextStyle(fontSize: 70)),
                const SizedBox(height: 20),
                Text(
                  t.yourLevelIs,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF6B7B99),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: lc.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: lc.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    ln,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: lc,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    _stat('📊', '$pct%', t.percentage),
                    const SizedBox(width: 12),
                    _stat('✅', '$_score/${_q.length}', t.correctLabel),
                    const SizedBox(width: 12),
                    _stat('📍', _lvl, t.level),
                  ],
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, _lvl),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lc,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      t.startFrom(_lvl),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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

  Widget _stat(String e, String v, String l) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(e, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            v,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D9B5C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    ),
  );
}
