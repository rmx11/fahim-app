import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/game_service.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _yellow = Color(0xFFFFB800);

  List<Map<String, dynamic>> _getAchievements(AppLocalizations t) {
    final gs = GameService();
    final l = gs.lessonsCompleted;
    final s = gs.streak;
    final x = gs.xp;
    return [
      {
        'name': t.firstLesson,
        'emoji': '🎯',
        'desc': t.firstLessonDesc,
        'unlocked': l >= 1,
      },
      {
        'name': t.fiveComplete,
        'emoji': '✋',
        'desc': t.fiveCompleteDesc,
        'unlocked': l >= 5,
      },
      {
        'name': t.halfWay,
        'emoji': '🌟',
        'desc': t.halfWayDesc,
        'unlocked': l >= 15,
      },
      {
        'name': t.completedAll,
        'emoji': '🏆',
        'desc': t.completedAllDesc,
        'unlocked': l >= 30,
      },
      {
        'name': t.persistent,
        'emoji': '🔥',
        'desc': t.persistentDesc,
        'unlocked': s >= 7,
      },
      {
        'name': t.addicted,
        'emoji': '💎',
        'desc': t.addictedDesc,
        'unlocked': s >= 30,
      },
      {
        'name': t.pointCollector,
        'emoji': '⭐',
        'desc': t.pointCollectorDesc,
        'unlocked': x >= 500,
      },
      {
        'name': t.legend,
        'emoji': '👑',
        'desc': t.legendDesc,
        'unlocked': x >= 2000,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final achievements = _getAchievements(t);
    final unlocked = achievements.where((a) => a['unlocked'] == true).length;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _card,
                  border: Border(
                    bottom: BorderSide(color: _border.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white54,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.achievements,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _yellow.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$unlocked / ${achievements.length}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _yellow,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: achievements.length,
                  itemBuilder: (ctx, i) {
                    final a = achievements[i];
                    final isUnlocked = a['unlocked'] as bool;
                    return GestureDetector(
                      onTap: () => _showDetail(context, a, t),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isUnlocked
                              ? _yellow.withValues(alpha: 0.08)
                              : _card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isUnlocked
                                ? _yellow.withValues(alpha: 0.25)
                                : _border,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              a['emoji'] as String,
                              style: TextStyle(
                                fontSize: 36,
                                color: isUnlocked
                                    ? null
                                    : Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              a['name'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isUnlocked
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              a['desc'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                color: isUnlocked
                                    ? Colors.white.withValues(alpha: 0.5)
                                    : Colors.white.withValues(alpha: 0.12),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (isUnlocked) ...[
                              const SizedBox(height: 6),
                              Text(
                                t.achieved,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _green,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(
    BuildContext context,
    Map<String, dynamic> a,
    AppLocalizations t,
  ) {
    final unlocked = a['unlocked'] as bool;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(a['emoji'] as String, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              a['name'] as String,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              a['desc'] as String,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              unlocked ? t.achieved : t.notAchieved,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: unlocked ? _green : Colors.white.withValues(alpha: 0.25),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.ok, style: const TextStyle(color: _green)),
          ),
        ],
      ),
    );
  }
}
