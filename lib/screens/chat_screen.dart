// ============================================================
// Fahim App — Chat Screen (شاشة الشات)
// lib/screens/chat_screen.dart
// ============================================================
// يدعم: نص + رسائل صوتية + صور
//
// الباكجات المطلوبة:
//   flutter pub add record audioplayers image_picker firebase_storage
// ============================================================

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/message_service.dart';
import 'user_profile_screen.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final Map<String, dynamic> conversation;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.conversation,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _bg      = Color(0xFF080E1A);
  static const _surface = Color(0xFF111827);
  static const _border  = Color(0xFF1F2937);
  static const _green   = Color(0xFF0D9B5C);
  static const _blue    = Color(0xFF1565C0);
  static const _red     = Color(0xFFDC2626);

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // تسجيل الصوت
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  int _recordDuration = 0;
  Timer? _recordTimer;
  String? _recordPath;

  // تشغيل الصوت
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingMessageId;

  // صور
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;

  // بيانات الطرف الآخر
  late String _otherName;
  late String _otherUserId;
  late Color _otherColor;

  // إظهار خيارات المرفقات
  bool _showAttachMenu = false;

  @override
  void initState() {
    super.initState();

    final participants = widget.conversation['participants'] as List<dynamic>? ?? [];

    if (widget.conversation['requestedBy'] == _currentUserId) {
      _otherName = widget.conversation['receiverName'] as String? ?? 'مستخدم';
      _otherColor = Color(widget.conversation['receiverColor'] as int? ?? 0xFF1565C0);
    } else {
      _otherName = widget.conversation['senderName'] as String? ?? 'مستخدم';
      _otherColor = Color(widget.conversation['senderColor'] as int? ?? 0xFF1565C0);
    }
    _otherUserId = participants.firstWhere((id) => id != _currentUserId, orElse: () => '');

    MessageService.markAsRead(widget.conversationId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _recorder.dispose();
    _audioPlayer.dispose();
    _recordTimer?.cancel();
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
              Expanded(child: _buildMessages()),
              if (_showAttachMenu) _buildAttachMenu(),
              if (_isRecording) _buildRecordingBar(),
              if (_isUploading) _buildUploadingBar(),
              _buildInputBar(),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _otherColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: _otherColor.withValues(alpha: 0.3)),
            ),
            child: Center(
              child: Text(
                _otherName.isNotEmpty ? _otherName[0] : '?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _otherColor),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_otherName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('متصل',
                    style: TextStyle(fontSize: 11, color: _green.withValues(alpha: 0.7))),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => UserProfileScreen(
                  userId: _otherUserId,
                  userName: _otherName,
                  userColor: _otherColor,
                ),
              ));
            },
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.person_outline_rounded, color: Colors.white54, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // الرسائل
  // ─────────────────────────────────────────
  Widget _buildMessages() {
    return StreamBuilder<QuerySnapshot>(
      stream: MessageService.getMessages(widget.conversationId),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _green));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    size: 48, color: Colors.white.withValues(alpha: 0.1)),
                const SizedBox(height: 12),
                Text('ابدأ المحادثة!',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
              ],
            ),
          );
        }

        final messages = snapshot.data!.docs;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });

        return ListView.builder(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: messages.length,
          itemBuilder: (ctx, i) {
            final msg = messages[i].data() as Map<String, dynamic>;
            final msgId = messages[i].id;
            final bool isMe = msg['senderId'] == _currentUserId;
            final String type = msg['type'] as String? ?? 'text';
            final bool showAvatar = !isMe && (i == 0 ||
                (messages[i - 1].data() as Map<String, dynamic>)['senderId'] == _currentUserId);

            return _MessageBubble(
              messageId: msgId,
              text: msg['text'] as String? ?? '',
              type: type,
              isMe: isMe,
              showAvatar: showAvatar,
              otherName: _otherName,
              otherColor: _otherColor,
              timestamp: msg['timestamp'],
              duration: msg['duration'] as int? ?? 0,
              isPlaying: _playingMessageId == msgId,
              onPlayVoice: () => _playVoice(msgId, msg['text'] as String? ?? ''),
              onStopVoice: _stopVoice,
            );
          },
        );
      },
    );
  }

  // ─────────────────────────────────────────
  // قائمة المرفقات
  // ─────────────────────────────────────────
  Widget _buildAttachMenu() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border.withValues(alpha: 0.3))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // صورة من الكاميرا
          _buildAttachOption(
            icon: Icons.camera_alt_rounded,
            label: 'كاميرا',
            color: _green,
            onTap: () => _pickImage(ImageSource.camera),
          ),
          // صورة من المعرض
          _buildAttachOption(
            icon: Icons.photo_library_rounded,
            label: 'معرض',
            color: _blue,
            onTap: () => _pickImage(ImageSource.gallery),
          ),
          // رسالة صوتية
          _buildAttachOption(
            icon: Icons.mic_rounded,
            label: 'صوتي',
            color: const Color(0xFFFF6B00),
            onTap: _startRecording,
          ),
        ],
      ),
    );
  }

  Widget _buildAttachOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() => _showAttachMenu = false);
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // شريط التسجيل
  // ─────────────────────────────────────────
  Widget _buildRecordingBar() {
    final minutes = (_recordDuration ~/ 60).toString().padLeft(2, '0');
    final seconds = (_recordDuration % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _red.withValues(alpha: 0.08),
        border: Border(top: BorderSide(color: _red.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          // مؤشر التسجيل
          Container(
            width: 10, height: 10,
            decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text('جاري التسجيل',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _red.withValues(alpha: 0.8))),
          const SizedBox(width: 10),
          Text('$minutes:$seconds',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _red)),
          const Spacer(),
          // زر الإلغاء
          GestureDetector(
            onTap: _cancelRecording,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('إلغاء',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.5))),
            ),
          ),
          const SizedBox(width: 8),
          // زر الإرسال
          GestureDetector(
            onTap: _stopAndSendRecording,
            child: Container(
              width: 42, height: 42,
              decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // شريط الرفع
  // ─────────────────────────────────────────
  Widget _buildUploadingBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: _blue.withValues(alpha: 0.08),
        border: Border(top: BorderSide(color: _blue.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18, height: 18,
            child: CircularProgressIndicator(color: _blue, strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text('جاري الرفع...',
              style: TextStyle(fontSize: 13, color: _blue.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // شريط الإدخال
  // ─────────────────────────────────────────
  Widget _buildInputBar() {
    if (_isRecording) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          // زر المرفقات
          GestureDetector(
            onTap: () => setState(() => _showAttachMenu = !_showAttachMenu),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: _showAttachMenu
                    ? _green.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _showAttachMenu ? Icons.close_rounded : Icons.add_rounded,
                size: 22,
                color: _showAttachMenu ? _green : Colors.white.withValues(alpha: 0.3),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // حقل الإدخال
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 100),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendTextMessage(),
                onTap: () {
                  if (_showAttachMenu) setState(() => _showAttachMenu = false);
                },
                decoration: InputDecoration(
                  hintText: 'اكتب رسالة...',
                  hintStyle: TextStyle(fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.2)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // زر الإرسال / المايك
          GestureDetector(
            onTap: _controller.text.trim().isEmpty ? _startRecording : _sendTextMessage,
            child: Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _controller.text.trim().isEmpty ? Icons.mic_rounded : Icons.send_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // إرسال رسالة نصية
  // ─────────────────────────────────────────
  void _sendTextMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    MessageService.sendMessage(
      conversationId: widget.conversationId,
      text: text,
      type: 'text',
    );

    _controller.clear();
    setState(() {});
  }

  // ─────────────────────────────────────────
  // تسجيل صوت
  // ─────────────────────────────────────────
  Future<void> _startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final path = '${Directory.systemTemp.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );

        setState(() {
          _isRecording = true;
          _recordDuration = 0;
          _recordPath = path;
          _showAttachMenu = false;
        });

        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() => _recordDuration++);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التسجيل: $e'),
            backgroundColor: _red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _stopAndSendRecording() async {
    try {
      _recordTimer?.cancel();
      final path = await _recorder.stop();

      setState(() => _isRecording = false);

      if (path != null && _recordDuration > 0) {
        setState(() => _isUploading = true);

        // رفع الملف لـ Firebase Storage
        final file = File(path);
        final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        final ref = FirebaseStorage.instance
            .ref('chat_voice/${widget.conversationId}/$fileName');

        await ref.putFile(file);
        final url = await ref.getDownloadURL();

        // إرسال الرسالة
        await MessageService.sendMessage(
          conversationId: widget.conversationId,
          text: url,
          type: 'voice',
        );

        // حفظ المدة
        // نحدّث آخر رسالة بالمدة
        final msgs = await FirebaseFirestore.instance
            .collection('conversations')
            .doc(widget.conversationId)
            .collection('messages')
            .orderBy('timestamp', descending: true)
            .limit(1)
            .get();

        if (msgs.docs.isNotEmpty) {
          await msgs.docs.first.reference.update({'duration': _recordDuration});
        }

        setState(() => _isUploading = false);
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
        _isUploading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: _red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _cancelRecording() async {
    _recordTimer?.cancel();
    await _recorder.stop();
    setState(() => _isRecording = false);
  }

  // ─────────────────────────────────────────
  // تشغيل صوت
  // ─────────────────────────────────────────
  Future<void> _playVoice(String messageId, String url) async {
    if (_playingMessageId == messageId) {
      _stopVoice();
      return;
    }

    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(url));

    setState(() => _playingMessageId = messageId);

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingMessageId = null);
    });
  }

  void _stopVoice() {
    _audioPlayer.stop();
    setState(() => _playingMessageId = null);
  }

  // ─────────────────────────────────────────
  // اختيار صورة
  // ─────────────────────────────────────────
  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (picked == null) return;

      setState(() => _isUploading = true);

      // رفع الصورة لـ Firebase Storage
      final file = File(picked.path);
      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance
          .ref('chat_images/${widget.conversationId}/$fileName');

      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      // إرسال الرسالة
      await MessageService.sendMessage(
        conversationId: widget.conversationId,
        text: url,
        type: 'image',
      );

      setState(() => _isUploading = false);
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: _red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}

// ─────────────────────────────────────────
// فقاعة الرسالة (نص + صوت + صورة)
// ─────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final String messageId;
  final String text;
  final String type;
  final bool isMe;
  final bool showAvatar;
  final String otherName;
  final Color otherColor;
  final dynamic timestamp;
  final int duration;
  final bool isPlaying;
  final VoidCallback onPlayVoice;
  final VoidCallback onStopVoice;

  const _MessageBubble({
    required this.messageId,
    required this.text,
    required this.type,
    required this.isMe,
    required this.showAvatar,
    required this.otherName,
    required this.otherColor,
    this.timestamp,
    this.duration = 0,
    this.isPlaying = false,
    required this.onPlayVoice,
    required this.onStopVoice,
  });

  static const _green = Color(0xFF0D9B5C);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe && showAvatar)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: otherColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(otherName[0],
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: otherColor)),
                ),
              ),
            )
          else if (!isMe)
            const SizedBox(width: 36),

          Flexible(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (type) {
      case 'voice':
        return _buildVoiceBubble();
      case 'image':
        return _buildImageBubble();
      default:
        return _buildTextBubble();
    }
  }

  // ── فقاعة نص ──
  Widget _buildTextBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe
            ? _green.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        ),
        border: Border.all(
          color: isMe
              ? _green.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text,
              style: TextStyle(
                fontSize: 14, height: 1.4,
                color: isMe
                    ? Colors.white.withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.7),
              )),
          const SizedBox(height: 3),
          Text(_getTime(timestamp),
              style: TextStyle(fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.2))),
        ],
      ),
    );
  }

  // ── فقاعة صوت ──
  Widget _buildVoiceBubble() {
    final minutes = (duration ~/ 60).toString().padLeft(2, '0');
    final seconds = (duration % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMe
            ? _green.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        ),
        border: Border.all(
          color: isMe
              ? _green.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // زر التشغيل
          GestureDetector(
            onTap: isPlaying ? onStopVoice : onPlayVoice,
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: isMe ? _green : otherColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: Colors.white, size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // موجة صوتية وهمية
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(12, (i) {
                  final h = (5 + (i * 3 % 11) + 2).toDouble();
                  return Container(
                    width: 3, height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: isPlaying
                          ? (isMe ? _green : otherColor)
                          : Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('$minutes:$seconds',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.4))),
                  const SizedBox(width: 8),
                  Text(_getTime(timestamp),
                      style: TextStyle(fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.2))),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── فقاعة صورة ──
  Widget _buildImageBubble() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isMe ? 16 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 16),
        ),
        border: Border.all(
          color: isMe
              ? _green.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(15),
          topRight: const Radius.circular(15),
          bottomLeft: Radius.circular(isMe ? 15 : 3),
          bottomRight: Radius.circular(isMe ? 3 : 15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة
            Image.network(
              text,
              width: 220,
              height: 180,
              fit: BoxFit.cover,
              loadingBuilder: (ctx, child, progress) {
                if (progress == null) return child;
                return Container(
                  width: 220, height: 180,
                  color: Colors.white.withValues(alpha: 0.05),
                  child: const Center(
                    child: CircularProgressIndicator(color: _green, strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (ctx, err, stack) {
                return Container(
                  width: 220, height: 180,
                  color: Colors.white.withValues(alpha: 0.05),
                  child: Icon(Icons.broken_image_rounded,
                      color: Colors.white.withValues(alpha: 0.2), size: 40),
                );
              },
            ),
            // الوقت
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: isMe
                  ? _green.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.07),
              child: Text(_getTime(timestamp),
                  style: TextStyle(fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.3))),
            ),
          ],
        ),
      ),
    );
  }

  String _getTime(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return '';
    final dt = timestamp.toDate();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
