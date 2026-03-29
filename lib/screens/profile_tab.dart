// ============================================================
// Fahim App — Profile Tab (حسابي + تقدمي + إعدادات)
// lib/screens/profile_tab.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/game_service.dart';
import '../services/user_service.dart';
import '../data/lesson_data.dart';
import 'login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const _bg     = Color(0xFF080E1A);
  static const _card   = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green  = Color(0xFF0D9B5C);
  static const _red    = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);
  static const _blue   = Color(0xFF1565C0);
  static const _purple = Color(0xFF7B1FA2);

  final GameService _gameService = GameService();
  bool _isUploadingPhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    setState(() {});
  }

  Map<String, dynamic> _getTitle() {
    final lessons = _gameService.lessonsCompleted;
    if (lessons >= 30) return {'title': 'خبير اللغة', 'emoji': '🏆', 'color': _yellow};
    if (lessons >= 20) return {'title': 'بطل الإنجليزي', 'emoji': '👑', 'color': _purple};
    if (lessons >= 10) return {'title': 'متعلم مجتهد', 'emoji': '🔥', 'color': const Color(0xFFFF6B00)};
    if (lessons >= 5) return {'title': 'طالب نشيط', 'emoji': '⭐', 'color': _yellow};
    if (lessons >= 1) return {'title': 'متعلم جديد', 'emoji': '🌱', 'color': _green};
    return {'title': 'مستكشف', 'emoji': '👋', 'color': const Color(0xFF6B7B99)};
  }

  String _getCurrentLevel() {
    final a1Lessons = LessonData.lessonsForLevel('A1');
    final a2Lessons = LessonData.lessonsForLevel('A2');
    bool a1Done = a1Lessons.every((l) => _gameService.isLessonCompleted(l.id));
    bool a2Done = a2Lessons.every((l) => _gameService.isLessonCompleted(l.id));
    if (a2Done) return 'B1';
    if (a1Done) return 'A2';
    return 'A1';
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'A1': return _green;
      case 'A2': return _blue;
      case 'B1': return _purple;
      default: return _green;
    }
  }

  List<Map<String, dynamic>> _getAchievements() {
    final lessons = _gameService.lessonsCompleted;
    final streak = _gameService.streak;
    final xp = _gameService.xp;
    return [
      {'name': 'أول درس', 'emoji': '🎯', 'desc': 'أكمل أول درس', 'unlocked': lessons >= 1},
      {'name': 'خمسة!', 'emoji': '✋', 'desc': 'أكمل 5 دروس', 'unlocked': lessons >= 5},
      {'name': 'نصف الطريق', 'emoji': '🌟', 'desc': 'أكمل 15 درس', 'unlocked': lessons >= 15},
      {'name': 'ختمتها!', 'emoji': '🏆', 'desc': 'أكمل كل المستويات', 'unlocked': lessons >= 30},
      {'name': 'مثابر', 'emoji': '🔥', 'desc': '7 أيام متواصلة', 'unlocked': streak >= 7},
      {'name': 'مدمن تعلم', 'emoji': '💎', 'desc': '30 يوم متواصل', 'unlocked': streak >= 30},
      {'name': 'جامع نقاط', 'emoji': '⭐', 'desc': 'اجمع 500 XP', 'unlocked': xp >= 500},
      {'name': 'أسطورة', 'emoji': '👑', 'desc': 'اجمع 2000 XP', 'unlocked': xp >= 2000},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null;
    final titleInfo = _getTitle();
    final currentLevel = _getCurrentLevel();
    final levelColor = _getLevelColor(currentLevel);
    final achievements = _getAchievements();
    final unlockedCount = achievements.where((a) => a['unlocked'] == true).length;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                const SizedBox(height: 16),

                // ── صورة البروفايل ──
                _buildAvatar(user, titleInfo),
                const SizedBox(height: 14),

                // ── الاسم ──
                _buildNameSection(user),
                const SizedBox(height: 6),

                // ── النبذة ──
                _buildBioSection(),
                const SizedBox(height: 12),

                // ── اللقب + المستوى ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _badge('${titleInfo['emoji']} ${titleInfo['title']}', titleInfo['color'] as Color),
                    const SizedBox(width: 8),
                    _badge('المستوى $currentLevel', levelColor),
                  ],
                ),
                const SizedBox(height: 24),

                // ── الإحصائيات ──
                Row(
                  children: [
                    _miniStat('🔥', '${_gameService.streak}', 'سلسلة'),
                    const SizedBox(width: 10),
                    _miniStat('📚', '${_gameService.lessonsCompleted}', 'دروس'),
                    const SizedBox(width: 10),
                    _miniStat('⭐', '${_gameService.xp}', 'XP'),
                    const SizedBox(width: 10),
                    _miniStat('💬', '${_gameService.wordsLearned}', 'كلمات'),
                  ],
                ),
                const SizedBox(height: 28),

                // ── الإنجازات ──
                Row(
                  children: [
                    Text('الإنجازات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: 0.6))),
                    const Spacer(),
                    Text('$unlockedCount / ${achievements.length}', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.3))),
                  ],
                ),
                const SizedBox(height: 12),
                _buildAchievementsGrid(achievements),
                const SizedBox(height: 28),

                // ── الإعدادات ──
                Text('الإعدادات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white.withValues(alpha: 0.6))),
                const SizedBox(height: 12),

                _settingItem(Icons.person_outline, 'تعديل الاسم', () => _showEditNameDialog()),
                _settingItem(Icons.camera_alt_outlined, 'تغيير الصورة', () => _showPhotoOptions()),
                _settingItem(Icons.edit_outlined, 'تعديل النبذة', () => _showEditBioDialog()),
                _settingItem(Icons.info_outline, 'عن التطبيق', () => _showAboutDialog()),
                _settingItem(Icons.delete_outline, 'إعادة التقدم', () => _showResetDialog(context)),

                const SizedBox(height: 20),

                // ── تسجيل دخول/خروج ──
                if (isLoggedIn)
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await UserService.setOnline(false);
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                                (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout, color: _red, size: 20),
                      label: const Text('تسجيل خروج', style: TextStyle(fontSize: 16, color: _red, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: _red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                if (!isLoggedIn)
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                        );
                      },
                      icon: const Icon(Icons.login, size: 20),
                      label: const Text('تسجيل دخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // صورة البروفايل مع زر التعديل
  // ─────────────────────────────────────────
  Widget _buildAvatar(User? user, Map<String, dynamic> titleInfo) {
    final photoUrl = user?.photoURL;

    return GestureDetector(
      onTap: () => _showPhotoOptions(),
      child: Stack(
        children: [
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: (titleInfo['color'] as Color).withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: (titleInfo['color'] as Color).withValues(alpha: 0.3), width: 3),
              image: photoUrl != null
                  ? DecorationImage(image: NetworkImage(photoUrl), fit: BoxFit.cover)
                  : null,
            ),
            child: _isUploadingPhoto
                ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : photoUrl == null
                ? Center(child: Text(titleInfo['emoji'] as String, style: const TextStyle(fontSize: 38)))
                : null,
          ),
          // أيقونة الكاميرا
          Positioned(
            bottom: 0, left: 0,
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
                border: Border.all(color: _bg, width: 2),
              ),
              child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // الاسم مع زر التعديل
  // ─────────────────────────────────────────
  Widget _buildNameSection(User? user) {
    final name = user?.displayName ?? 'متعلم جديد';
    final email = user?.email ?? '';
    final phone = user?.phoneNumber ?? '';
    final subtitle = email.isNotEmpty ? email : (phone.isNotEmpty ? phone : '');

    return Column(
      children: [
        GestureDetector(
          onTap: () => _showEditNameDialog(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(width: 6),
              Icon(Icons.edit_rounded, size: 16, color: Colors.white.withValues(alpha: 0.3)),
            ],
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.35))),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────
  // النبذة
  // ─────────────────────────────────────────
  Widget _buildBioSection() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (ctx, snap) {
        final bio = snap.hasData && snap.data!.exists
            ? (snap.data!.data() as Map<String, dynamic>)['bio'] as String? ?? ''
            : '';

        return GestureDetector(
          onTap: () => _showEditBioDialog(),
          child: Text(
            bio.isEmpty ? 'اضغط لإضافة نبذة عنك...' : bio,
            style: TextStyle(
              fontSize: 13,
              color: bio.isEmpty ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.5),
              fontStyle: bio.isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────
  // ديالوج تعديل الاسم
  // ─────────────────────────────────────────
  void _showEditNameDialog() {
    final controller = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('تعديل الاسم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'اكتب اسمك الجديد',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
              filled: true,
              fillColor: _bg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
                child: Text('إلغاء', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
            TextButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(ctx);
                  await UserService.updateName(name);
                  setState(() {});
                }
              },
              child: const Text('حفظ', style: TextStyle(color: _green, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // خيارات تغيير الصورة
  // ─────────────────────────────────────────
  void _showPhotoOptions() {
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
              const Text('تغيير الصورة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _photoOption(Icons.camera_alt_rounded, 'كاميرا', _green, () {
                    Navigator.pop(ctx);
                    _changePhoto(ImageSource.camera);
                  }),
                  _photoOption(Icons.photo_library_rounded, 'معرض', _blue, () {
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

  Widget _photoOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6))),
        ],
      ),
    );
  }

  Future<void> _changePhoto(ImageSource source) async {
    setState(() => _isUploadingPhoto = true);
    try {
      await UserService.updatePhoto(source);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: _red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
    setState(() => _isUploadingPhoto = false);
  }

  // ─────────────────────────────────────────
  // ديالوج تعديل النبذة
  // ─────────────────────────────────────────
  void _showEditBioDialog() {
    final controller = TextEditingController();

    // جلب النبذة الحالية
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance.collection('users').doc(uid).get().then((doc) {
        if (doc.exists) {
          controller.text = (doc.data() as Map<String, dynamic>)['bio'] as String? ?? '';
        }
      });
    }

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('النبذة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            maxLines: 3,
            maxLength: 100,
            decoration: InputDecoration(
              hintText: 'اكتب نبذة قصيرة عنك...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
              filled: true,
              fillColor: _bg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              counterStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
                child: Text('إلغاء', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await UserService.updateBio(controller.text.trim());
              },
              child: const Text('حفظ', style: TextStyle(color: _green, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // باقي الويدجتات
  // ─────────────────────────────────────────
  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _miniStat(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.35))),
        ]),
      ),
    );
  }

  Widget _settingItem(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
      child: ListTile(
        leading: Icon(icon, color: _green),
        title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.white)),
        trailing: Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildAchievementsGrid(List<Map<String, dynamic>> achievements) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final a = achievements[index];
        final unlocked = a['unlocked'] as bool;
        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: _card,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(a['emoji'] as String, style: const TextStyle(fontSize: 44)),
                  const SizedBox(height: 12),
                  Text(a['name'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(a['desc'] as String, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
                  const SizedBox(height: 8),
                  Text(unlocked ? '✅ محقق!' : '🔒 لم يتحقق بعد',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: unlocked ? _green : Colors.white.withValues(alpha: 0.25))),
                ]),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('تمام', style: TextStyle(color: _green)))],
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: unlocked ? _yellow.withValues(alpha: 0.08) : _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: unlocked ? _yellow.withValues(alpha: 0.2) : _border),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(a['emoji'] as String, style: TextStyle(fontSize: 26, color: unlocked ? null : Colors.white.withValues(alpha: 0.15))),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(a['name'] as String, textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: unlocked ? Colors.white.withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.15))),
              ),
            ]),
          ),
        );
      },
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Fahim', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: _green, fontSize: 22)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎓', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text('تعلّم الإنجليزي بسهولة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: 4),
          Text('450 سؤال • 3 مستويات • صوت', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 12)),
          const SizedBox(height: 8),
          Text('الإصدار 2.2.0', style: TextStyle(color: Colors.white.withValues(alpha: 0.25)), textAlign: TextAlign.center),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام', style: TextStyle(color: _green)))],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إعادة التقدم؟', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: _red)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('سيتم مسح كل تقدمك ونقاطك وإنجازاتك', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
            const SizedBox(height: 16),
            Text('اكتب "مسح" للتأكيد:', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.35))),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'اكتب هنا...', hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.15)),
                filled: true, fillColor: _bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ]),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(color: _green))),
            TextButton(
              onPressed: () async {
                if (controller.text.trim() == 'مسح') {
                  await GameService().reset();
                  if (ctx.mounted) Navigator.pop(ctx);
                  setState(() {});
                }
              },
              child: const Text('مسح الكل', style: TextStyle(color: _red, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
