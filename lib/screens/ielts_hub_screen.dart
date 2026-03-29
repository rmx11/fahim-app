// ============================================================
// Fahim App — IELTS Hub Screen
// Location: lib/screens/ielts_hub_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'ielts_reading_test_screen.dart';

class IeltsHubScreen extends StatelessWidget {
  const IeltsHubScreen({super.key});

  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _blue = Color(0xFF1565C0);
  static const _green = Color(0xFF0D9B5C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: _bg,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text('مركز IELTS',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: Colors.white)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F1726), _bg],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: -40, bottom: -20,
                      child: Icon(Icons.school_rounded,
                          size: 180, color: Colors.white.withValues(alpha: 0.03)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Info
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _blue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.info_outline_rounded,
                              color: _blue, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'اختبارات محاكية لاختبار IELTS الحقيقي\nالصعوبة: متوسطة → صعبة',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.6),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Reading Test Card
                _TestCard(
                  title: 'اختبار القراءة',
                  subtitle: 'IELTS Academic Reading',
                  icon: Icons.menu_book_rounded,
                  colors: [_blue, const Color(0xFF0D47A1)],
                  details: ['3 قطع', '45 سؤال', '60 دقيقة', 'متوسط → صعب'],
                  topics: ['التكنولوجيا والمجتمع', 'إصلاح التعليم', 'الأطفال والكمبيوتر'],
                  qTypes: ['True/False/Not Given', 'اختيار من متعدد', 'إكمال الفراغ'],
                  onStart: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const IeltsReadingTestScreen()),
                  ),
                ),
                const SizedBox(height: 20),

                // Listening Test Card — مقفل (قريباً)
                _LockedTestCard(
                  title: 'اختبار الاستماع',
                  subtitle: 'IELTS Listening',
                  icon: Icons.headphones_rounded,
                  details: ['4 أقسام', '60 سؤال', '30 دقيقة', 'تصاعدي'],
                ),
                const SizedBox(height: 24),

                // Tips
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.tips_and_updates_rounded,
                                color: Color(0xFFFFB800), size: 22),
                            SizedBox(width: 8),
                            Text('نصائح للاختبار',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _tip('اقرأ الأسئلة أولاً ثم ابحث في النص'),
                        _tip('لا تقضِ وقتاً طويلاً على سؤال واحد'),
                        _tip('في True/False/NG — ابحث عن الكلمات المفتاحية'),
                        _tip('راجع إجاباتك إذا تبقى وقت'),
                        _tip('تدرّب على إدارة الوقت بين القطع'),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              color: Color(0xFF0D9B5C), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.5),
                    height: 1.4)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
class _TestCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final List<Color> colors;
  final List<String> details, topics, qTypes;
  final VoidCallback onStart;

  const _TestCard({
    required this.title, required this.subtitle, required this.icon,
    required this.colors, required this.details, required this.topics,
    required this.qTypes, required this.onStart,
  });

  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: colors[0].withValues(alpha: 0.15),
              blurRadius: 20, offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(subtitle,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: details
                    .map((d) => Expanded(
                  child: Column(
                    children: [
                      Text(d,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.5)),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ))
                    .toList(),
              ),
            ),

            Divider(color: _border, height: 1),

            // Topics
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('المواضيع:',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.4))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8, runSpacing: 6,
                    children: topics
                        .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors[0].withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(t,
                          style: TextStyle(
                              fontSize: 11, color: colors[0],
                              fontWeight: FontWeight.w500)),
                    ))
                        .toList(),
                  ),
                ],
              ),
            ),

            // Question Types
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أنواع الأسئلة:',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.4))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8, runSpacing: 6,
                    children: qTypes
                        .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(t,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.5))),
                    ))
                        .toList(),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors[0],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('ابدأ الاختبار',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Locked Test Card — قريباً
// ═══════════════════════════════════════════════════════════════
class _LockedTestCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final List<String> details;

  const _LockedTestCard({
    required this.title, required this.subtitle,
    required this.icon, required this.details,
  });

  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Opacity(
        opacity: 0.5,
        child: Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: Colors.white54, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700,
                                  color: Colors.white54)),
                          Text(subtitle,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.3))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lock_rounded, color: Color(0xFFFFB800), size: 14),
                          SizedBox(width: 4),
                          Text('قريباً',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                  color: Color(0xFFFFB800))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: details
                      .map((d) => Expanded(
                    child: Text(d,
                        style: TextStyle(fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.3)),
                        textAlign: TextAlign.center),
                  ))
                      .toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: null,
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: Colors.white.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.lock_outline, color: Colors.white24, size: 18),
                    label: const Text('قريباً — يحتاج ملفات صوتية',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                            color: Colors.white24)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}