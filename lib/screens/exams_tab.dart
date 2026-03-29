// ============================================================
// Fahim App — Exams Tab (محسّن بالكامل)
// lib/screens/exams_tab.dart
// ============================================================

import 'package:flutter/material.dart';
import 'daily_challenge_screen.dart';
import 'quick_quiz_screen.dart';
import 'grammar_test_screen.dart';
import 'ielts_hub_screen.dart';
import '../services/game_service.dart';

class ExamsTab extends StatelessWidget {
  const ExamsTab({super.key});

  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _orange = Color(0xFFFF6B00);
  static const _yellow = Color(0xFFFFB800);
  static const _blue = Color(0xFF1565C0);
  static const _purple = Color(0xFF7B1FA2);

  @override
  Widget build(BuildContext context) {
    final gs = GameService();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text('الاختبارات',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
                const SizedBox(height: 24),

                // ═══════════════════════════════
                // تحدي اليوم — كارت عريض مميز
                // ═══════════════════════════════
                _DailyChallengeCard(
                  streak: gs.streak,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const DailyChallengeScreen())),
                ),
                const SizedBox(height: 16),

                // ═══════════════════════════════
                // سريع + Grammar — جنب بعض
                // ═══════════════════════════════
                Row(
                  children: [
                    Expanded(
                      child: _MiniCard(
                        title: 'اختبار سريع',
                        icon: Icons.bolt_rounded,
                        color: _green,
                        sub1: '5 أسئلة',
                        sub2: '3 دقائق',
                        badge: 'عشوائي',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const QuickQuizScreen())),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniCard(
                        title: 'Grammar',
                        icon: Icons.spellcheck_rounded,
                        color: _purple,
                        sub1: '30 سؤال',
                        sub2: '20 دقيقة',
                        badge: 'A1→B2',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const GrammarTestScreen())),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ═══════════════════════════════
                // IELTS — مصغر
                // ═══════════════════════════════
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: _blue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.school_rounded, color: _blue, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text('اختبارات IELTS',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                ]),
                const SizedBox(height: 12),

                _IeltsCard(
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const IeltsHubScreen())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
class _DailyChallengeCard extends StatelessWidget {
  final int streak;
  final VoidCallback onTap;
  const _DailyChallengeCard({required this.streak, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFFF6B00), Color(0xFFFFB800)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(
                color: const Color(0xFFFF6B00).withValues(alpha: 0.35),
                blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 26),
                  SizedBox(width: 8),
                  Text('تحدي اليوم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                ]),
                const SizedBox(height: 8),
                Text('10 أسئلة جديدة • 8 دقائق',
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Text('ابدأ التحدي →',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ]),
            ),
            if (streak > 0)
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$streak', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                  const Text('🔥', style: TextStyle(fontSize: 14)),
                ]),
              )
            else
              Container(
                width: 65, height: 65,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
              ),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
class _MiniCard extends StatelessWidget {
  final String title, sub1, sub2, badge;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MiniCard({required this.title, required this.icon, required this.color,
    required this.sub1, required this.sub2, required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
              ),
            ]),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 6),
            Text('$sub1 • $sub2', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.4))),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
class _IeltsCard extends StatelessWidget {
  final VoidCallback onTap;
  const _IeltsCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(
                color: const Color(0xFF1565C0).withValues(alpha: 0.25),
                blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('مركز IELTS',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text('القراءة 45 سؤال • الاستماع قريباً',
                  style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
            ])),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 14),
            ),
          ]),
        ),
      ),
    );
  }
}
