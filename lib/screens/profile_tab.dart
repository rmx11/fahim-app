import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_localizations.dart';
import '../services/game_service.dart';
import '../services/user_service.dart';
import '../data/lesson_data.dart';
import 'achievements_screen.dart';
import 'settings_screen.dart';
import 'visitors_screen.dart';
import 'login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _yellow = Color(0xFFFFB800);
  static const _blue = Color(0xFF1565C0);
  static const _purple = Color(0xFF7B1FA2);
  static const _red = Color(0xFFDC2626);

  final GameService _gs = GameService();
  bool _isUploadingPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {});
  }

  Map<String, dynamic> _getTitle(AppLocalizations t) {
    final l = _gs.lessonsCompleted;
    if (l >= 30)
      return {'title': t.langExpert, 'emoji': '🏆', 'color': _yellow};
    if (l >= 20)
      return {'title': t.englishChamp, 'emoji': '👑', 'color': _purple};
    if (l >= 10)
      return {
        'title': t.hardWorker,
        'emoji': '🔥',
        'color': const Color(0xFFFF6B00),
      };
    if (l >= 5)
      return {'title': t.activeLearner, 'emoji': '⭐', 'color': _yellow};
    if (l >= 1) return {'title': t.newLearner, 'emoji': '🌱', 'color': _green};
    return {
      'title': t.explorer,
      'emoji': '👋',
      'color': const Color(0xFF6B7B99),
    };
  }

  String _getCurrentLevel() {
    final a1 = LessonData.lessonsForLevel('A1');
    final a2 = LessonData.lessonsForLevel('A2');
    if (a2.every((l) => _gs.isLessonCompleted(l.id))) return 'B1';
    if (a1.every((l) => _gs.isLessonCompleted(l.id))) return 'A2';
    return 'A1';
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'A1':
        return _green;
      case 'A2':
        return _blue;
      case 'B1':
        return _purple;
      default:
        return _green;
    }
  }

  int _getUnlockedCount() {
    final l = _gs.lessonsCompleted;
    final s = _gs.streak;
    final x = _gs.xp;
    int c = 0;
    if (l >= 1) c++;
    if (l >= 5) c++;
    if (l >= 15) c++;
    if (l >= 30) c++;
    if (s >= 7) c++;
    if (s >= 30) c++;
    if (x >= 500) c++;
    if (x >= 2000) c++;
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;
    final titleInfo = _getTitle(t);
    final level = _getCurrentLevel();
    final levelColor = _getLevelColor(level);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  _buildAvatar(user, titleInfo),
                  const SizedBox(height: 14),
                  Text(
                    user?.displayName ?? t.newLearner,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildBio(t),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chip(
                        '${titleInfo['emoji']} ${titleInfo['title']}',
                        titleInfo['color'] as Color,
                      ),
                      const SizedBox(width: 8),
                      _chip(t.levelLabel(level), levelColor),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _stat('🔥', '${_gs.streak}', t.streak),
                      const SizedBox(width: 10),
                      _stat('📚', '${_gs.lessonsCompleted}', t.lessons),
                      const SizedBox(width: 10),
                      _stat('⭐', '${_gs.xp}', 'XP'),
                      const SizedBox(width: 10),
                      _stat('💬', '${_gs.wordsLearned}', t.words),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildVisitorsCard(t),
                  const SizedBox(height: 12),
                  _menuCard(
                    Icons.emoji_events_rounded,
                    t.achievements,
                    t.achievementsCount(_getUnlockedCount()),
                    _yellow,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AchievementsScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _menuCard(
                    Icons.settings_rounded,
                    t.settings,
                    t.settingsSubtitle,
                    _green,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ).then((_) => setState(() {})),
                  ),
                  const SizedBox(height: 28),
                  if (isLoggedIn)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await UserService.setOnline(false);
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted)
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (r) => false,
                            );
                        },
                        icon: const Icon(Icons.logout, color: _red, size: 18),
                        label: Text(
                          t.logout,
                          style: const TextStyle(
                            fontSize: 15,
                            color: _red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: _red.withValues(alpha: 0.3)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (r) => false,
                            ),
                        icon: const Icon(Icons.login, size: 18),
                        label: Text(
                          t.login,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVisitorsCard(AppLocalizations t) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('visitors')
          .orderBy('visitedAt', descending: true)
          .limit(3)
          .snapshots(),
      builder: (ctx, snap) {
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VisitorsScreen()),
          ),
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _purple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.visibility_rounded,
                    color: _purple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.profileVisitors,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (snap.hasData && snap.data!.docs.isNotEmpty)
                        Row(
                          children: [
                            ...snap.data!.docs.take(3).map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final name =
                                  data['visitorName'] as String? ?? '?';
                              return Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: _purple.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      name[0],
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: _purple,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 6),
                            Text(
                              t.visitedRecently,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          t.noVisitorsYet,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white.withValues(alpha: 0.2),
                  size: 22,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(User? user, Map<String, dynamic> titleInfo) {
    final photoUrl = user?.photoURL;
    final color = titleInfo['color'] as Color;
    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Stack(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.3), width: 3),
              image: photoUrl != null
                  ? DecorationImage(
                      image: NetworkImage(photoUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _isUploadingPhoto
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : photoUrl == null
                ? Center(
                    child: Text(
                      titleInfo['emoji'] as String,
                      style: const TextStyle(fontSize: 36),
                    ),
                  )
                : null,
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
                border: Border.all(color: _bg, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBio(AppLocalizations t) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (ctx, snap) {
        final bio = snap.hasData && snap.data!.exists
            ? (snap.data!.data() as Map<String, dynamic>)['bio'] as String? ??
                  ''
            : '';
        return Text(
          bio.isEmpty ? t.addBioHint : bio,
          style: TextStyle(
            fontSize: 13,
            color: bio.isEmpty
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.45),
            fontStyle: bio.isEmpty ? FontStyle.italic : FontStyle.normal,
          ),
          textAlign: TextAlign.center,
        );
      },
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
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
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              color: Colors.white.withValues(alpha: 0.2),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  void _showPhotoOptions() {
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.changePhoto,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _photoOpt(Icons.camera_alt_rounded, t.camera, _green, () {
                    Navigator.pop(ctx);
                    _changePhoto(ImageSource.camera);
                  }),
                  _photoOpt(Icons.photo_library_rounded, t.gallery, _blue, () {
                    Navigator.pop(ctx);
                    _changePhoto(ImageSource.gallery);
                  }),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoOpt(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changePhoto(ImageSource source) async {
    setState(() => _isUploadingPhoto = true);
    try {
      await UserService.updatePhoto(source);
    } catch (_) {}
    setState(() => _isUploadingPhoto = false);
  }
}
