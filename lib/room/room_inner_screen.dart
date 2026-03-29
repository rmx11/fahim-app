// ============================================================
// Fahim App — Room Inner Screen (داخل الغرفة الصوتية)
// lib/room/room_inner_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/user_profile_screen.dart';
import 'room_mic_seats.dart';
import 'room_chat_section.dart';
import 'room_controls.dart';

class RoomInnerScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  const RoomInnerScreen({super.key, required this.room});

  @override
  State<RoomInnerScreen> createState() => _RoomInnerScreenState();
}

class _RoomInnerScreenState extends State<RoomInnerScreen> {
  static const _bg      = Color(0xFF080E1A);
  static const _surface = Color(0xFF111827);
  static const _border  = Color(0xFF1F2937);
  static const _green   = Color(0xFF0D9B5C);
  static const _red     = Color(0xFFDC2626);
  static const _yellow  = Color(0xFFFFB800);

  bool _isMuted = true;
  bool _handRaised = false;
  bool _isOnMic = false; // هل أنا على مقعد مايك
  late String _roomName;
  final String _myName = FirebaseAuth.instance.currentUser?.displayName ?? 'أنا';

  bool get _isOwner {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final ownerId = widget.room['ownerId'] as String? ?? '';
    return uid.isNotEmpty && uid == ownerId;
  }

  // TODO(ahmed): استبدل بـ بيانات LiveKit الحقيقية
  late List<Map<String, dynamic>> _micSeats;

  final List<Map<String, dynamic>> _listeners = [
    {'name': 'محمد',  'color': const Color(0xFF7B1FA2)},
    {'name': 'نورة',  'color': const Color(0xFFFF6B00)},
    {'name': 'خالد',  'color': const Color(0xFF1565C0)},
    {'name': 'ريم',   'color': const Color(0xFFE91E63)},
    {'name': 'فهد',   'color': const Color(0xFF0D9B5C)},
  ];

  final List<Map<String, dynamic>> _chatMessages = [
    {'type': 'system', 'text': 'مرحباً بكم! تحدثوا بالإنجليزية 🎯'},
    {'type': 'user',   'name': 'سارة',   'text': 'Hello everyone!'},
    {'type': 'system', 'text': 'انضم محمد إلى الغرفة'},
  ];

  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _roomName = widget.room['name'] as String? ?? 'غرفة صوتية';

    // بيانات مؤقتة — TODO(ahmed): استبدل بـ LiveKit
    _micSeats = [
      {'id': 1, 'name': 'سارة',  'isSpeaking': false, 'isHost': false, 'hasUser': true},
      {'id': 2, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 3, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 4, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 5, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 6, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 7, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
      {'id': 8, 'name': '',      'isSpeaking': false, 'isHost': false, 'hasUser': false},
    ];
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      RoomMicSeats(
                        seats: _micSeats,
                        currentUserName: _myName,
                        onSeatAction: _handleSeatAction,
                      ),
                      const SizedBox(height: 18),
                      _buildListeners(),
                      const SizedBox(height: 14),
                      RoomChatSection(
                        messages: _chatMessages,
                        controller: _chatController,
                        scrollController: _chatScrollController,
                        onSend: _sendMessage,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────
  Widget _buildHeader() {
    final speakerCount = _micSeats.where((s) => s['hasUser'] == true).length;
    final listenerCount = _listeners.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showLeaveDialog,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: Colors.white54, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(_roomName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                overflow: TextOverflow.ellipsis),
          ),
          // عداد
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_rounded, size: 14, color: _green),
                const SizedBox(width: 5),
                Text('${speakerCount + listenerCount}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _green)),
              ],
            ),
          ),
          if (_isOwner) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showRoomSettings,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.settings_rounded, color: Colors.white54, size: 18),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // المستمعين
  // ─────────────────────────────────────────
  Widget _buildListeners() {
    if (_listeners.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.headphones_rounded, size: 14,
                  color: Colors.white.withValues(alpha: 0.35)),
              const SizedBox(width: 6),
              Text('المستمعين',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.35))),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('${_listeners.length}',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.35))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 68,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _listeners.length,
            itemBuilder: (ctx, i) {
              final l = _listeners[i];
              final Color color = l['color'] as Color;
              final String name = l['name'] as String;
              return GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => UserProfileScreen(
                      userId: 'listener_$i', userName: name, userColor: color),
                )),
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Column(
                    children: [
                      Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: color.withValues(alpha: 0.3)),
                        ),
                        child: Center(
                          child: Text(name[0],
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(name, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.4))),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // شريط الأسفل
  // ─────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border.withValues(alpha: 0.5))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // حقل الإدخال
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _chatController,
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                    decoration: InputDecoration(
                      hintText: 'اكتب تعليق...',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.2)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _sendMessage(_chatController.text),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // أزرار التحكم
          RoomControls(
            isMuted: _isMuted,
            handRaised: _handRaised,
            onToggleMute: () {
              setState(() => _isMuted = !_isMuted);
              // TODO(ahmed): تبديل المايك في LiveKit
            },
            onToggleHand: () {
              setState(() => _handRaised = !_handRaised);
              if (_handRaised) {
                _addSystemMessage('${_myName} رفع يده ✋');
              }
              // TODO(ahmed): إرسال حالة رفع اليد
            },
            onLeave: _showLeaveDialog,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // أحداث المقاعد
  // ─────────────────────────────────────────
  void _handleSeatAction(Map<String, dynamic> seat, SeatAction action) {
    switch (action) {
      case SeatAction.requestMic:
        _showRequestMicDialog(seat);
        break;
      case SeatAction.stepDown:
        _showStepDownDialog(seat);
        break;
      case SeatAction.viewProfile:
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => UserProfileScreen(
            userId: 'user_${seat['id']}',
            userName: seat['name'] as String,
            userColor: const Color(0xFF0D9B5C),
          ),
        ));
        break;
      case SeatAction.sitDown:
        break;
    }
  }

  // ── طلب مايك — يجلس على أول مقعد فاضي بالترتيب ──
  void _showRequestMicDialog(Map<String, dynamic> seat) {
    // لو أنا بالفعل على مقعد
    if (_isOnMic) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('أنت بالفعل على المايك'),
            backgroundColor: _yellow, behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }

    // أول مقعد فاضي بالترتيب
    final firstEmpty = _micSeats.firstWhere(
          (s) => s['hasUser'] == false,
      orElse: () => {},
    );

    if (firstEmpty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('كل المقاعد ممتلئة'),
            backgroundColor: _red, behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }

    final seatNumber = firstEmpty['id'];

    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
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
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: _green.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.mic_rounded, color: _green, size: 30),
              ),
              const SizedBox(height: 16),
              const Text('طلب مايك',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 8),
              Text('بتجلس على المقعد $seatNumber',
                  style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('إلغاء',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                                  color: Colors.white54)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _sitOnMic(firstEmpty);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('اجلس على المايك',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── نزول من المايك ──
  void _showStepDownDialog(Map<String, dynamic> seat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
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
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: _yellow.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: _yellow.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.mic_off_rounded, color: _yellow, size: 30),
              ),
              const SizedBox(height: 16),
              const Text('نزول من المايك',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 8),
              Text('بترجع للمستمعين',
                  style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('البقاء',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                                  color: Colors.white54)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _stepDownFromMic(seat);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _yellow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('نزول',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── جلوس على المايك (أول مقعد فاضي بالترتيب) ──
  void _sitOnMic(Map<String, dynamic> seat) {
    setState(() {
      final seatId = seat['id'] as int;
      final index = _micSeats.indexWhere((s) => s['id'] == seatId);
      if (index != -1) {
        _micSeats[index] = {
          ..._micSeats[index],
          'hasUser': true,
          'name': _myName,
          'isSpeaking': false,
          'isHost': false,
        };
        _isOnMic = true;
        _isMuted = true;
      }
    });
    _addSystemMessage('$_myName جلس على المقعد ${seat['id']} 🎤');
    // TODO(ahmed): ربط بـ LiveKit — تفعيل المايك
  }

  // ── نزول من المايك ──
  void _stepDownFromMic(Map<String, dynamic> seat) {
    setState(() {
      final seatId = seat['id'] as int;
      final index = _micSeats.indexWhere((s) => s['id'] == seatId);
      if (index != -1) {
        _micSeats[index] = {
          ..._micSeats[index],
          'hasUser': false,
          'name': '',
          'isSpeaking': false,
          'isHost': false,
        };
        _isOnMic = false;
      }
    });
    _addSystemMessage('$_myName نزل من المايك');
    // TODO(ahmed): ربط بـ LiveKit — إيقاف المايك
  }

  // ─────────────────────────────────────────
  // الشات
  // ─────────────────────────────────────────
  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _chatMessages.add({'type': 'user', 'name': _myName, 'text': text.trim()});
      _chatController.clear();
    });
    _scrollChatDown();
  }

  void _addSystemMessage(String text) {
    setState(() {
      _chatMessages.add({'type': 'system', 'text': text});
    });
    _scrollChatDown();
  }

  void _scrollChatDown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ─────────────────────────────────────────
  // إعدادات الغرفة
  // ─────────────────────────────────────────
  void _showRoomSettings() {
    final nameController = TextEditingController(text: _roomName);
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Text('إعدادات الغرفة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 20),
              Text('اسم الغرفة', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'اكتب اسم غرفتك',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                  filled: true, fillColor: _bg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final newName = nameController.text.trim();
                    if (newName.isNotEmpty) {
                      final uid = FirebaseAuth.instance.currentUser?.uid;
                      if (uid != null) {
                        await FirebaseFirestore.instance
                            .collection('user_rooms').doc(uid).update({'name': newName});
                        setState(() => _roomName = newName);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
                  ),
                  child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // ديالوج الخروج
  // ─────────────────────────────────────────
  void _showLeaveDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('مغادرة الغرفة؟',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          content: Text('هل تريد الخروج من الغرفة؟',
              style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.6))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
                child: Text('البقاء', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
            TextButton(
              onPressed: () { Navigator.pop(ctx); Navigator.pop(context); },
              child: const Text('خروج', style: TextStyle(color: _red, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
