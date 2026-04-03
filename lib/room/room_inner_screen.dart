import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

import '../screens/user_profile_screen.dart';
import '../services/admin_service.dart';
import '../services/livekit_service.dart';
import '../services/livekit_room_service.dart';
import '../services/room_permission_service.dart';
import 'room_chat_section.dart';
import 'room_controls.dart';
import 'room_mic_seats.dart';

class RoomInnerScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  const RoomInnerScreen({super.key, required this.room});
  @override
  State<RoomInnerScreen> createState() => _RoomInnerScreenState();
}

class _RoomInnerScreenState extends State<RoomInnerScreen> with WidgetsBindingObserver {
  static const _bg = Color(0xFF080E1A);
  static const _surface = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _red = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);
  static const _seatCount = 8;
  static const _avatarColors = <Color>[
    Color(0xFF0D9B5C), Color(0xFF1565C0), Color(0xFFFF6B00),
    Color(0xFF7B1FA2), Color(0xFFE91E63), Color(0xFF00897B),
    Color(0xFFFFB800), Color(0xFF5C6BC0),
  ];

  late final LiveKitRoomService _liveKitRoomService;
  late final LiveKitService _liveKitService;
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  final List<Map<String, dynamic>> _chatMessages = [
    {'type': 'system', 'text': 'مرحباً بك في الغرفة'},
  ];

  final Map<String, String> _photoCache = {};

  bool _canSpeak = false;
  bool _isAdmin = false;
  bool _micRequested = false;
  List<Map<String, dynamic>> _pendingRequests = [];
  Set<String> _approvedSpeakerIds = {};
  StreamSubscription? _requestsSub;
  StreamSubscription? _speakersSub;

  bool _handRaised = false;
  bool _isLeaving = false;
  bool _isRetrying = false;
  bool _didPrintFirebaseUser = false;
  String? _lastErrorShown;
  late String _roomName;

  String get _myUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  String get _myName {
    final displayName = FirebaseAuth.instance.currentUser?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    return 'أنا';
  }

  String get _roomId {
    final id = (widget.room['id'] as String?)?.trim() ?? '';
    if (id.isNotEmpty) return id;
    return (widget.room['ownerId'] as String?)?.trim() ?? '';
  }

  String get _ownerId => widget.room['ownerId'] as String? ?? '';

  bool get _isOwner => _myUid.isNotEmpty && _myUid == _ownerId;

  /// هل المستخدم الحالي سوبر أدمن (صاحب التطبيق)
  bool get _isSuperAdmin => AdminService.currentIsAdmin;

  /// هل عنده صلاحية هوست (مالك الغرفة أو سوبر أدمن)
  bool get _hasHostPower => _isOwner || _isSuperAdmin;

  List<Participant> get _participants {
    final participants = _liveKitRoomService.joinedParticipants.toList();
    participants.sort((a, b) {
      if (a is LocalParticipant && b is! LocalParticipant) return -1;
      if (b is LocalParticipant && a is! LocalParticipant) return 1;
      return _participantName(a).compareTo(_participantName(b));
    });
    return participants;
  }

  List<Map<String, dynamic>> get _micSeats {
    final speakers = _participants.where((p) {
      final uid = _participantIdentity(p);
      return RoomPermissionService.isHost(_ownerId, uid) ||
          AdminService.isAdmin(uid) ||
          _approvedSpeakerIds.contains(uid);
    }).toList();

    return List<Map<String, dynamic>>.generate(_seatCount, (index) {
      if (index >= speakers.length) {
        return {'id': index + 1, 'name': '', 'isSpeaking': false, 'isHost': false, 'hasUser': false, 'participant': null, 'photoUrl': ''};
      }
      final participant = speakers[index];
      final uid = _participantIdentity(participant);
      return {
        'id': index + 1, 'name': _participantName(participant),
        'isSpeaking': participant.isSpeaking,
        'isHost': RoomPermissionService.isHost(_ownerId, uid) || AdminService.isAdmin(uid),
        'hasUser': true, 'participant': participant,
        'photoUrl': _photoCache[uid] ?? '',
      };
    });
  }

  List<Map<String, dynamic>> get _listeners {
    final listeners = _participants.where((p) {
      final uid = _participantIdentity(p);
      return !RoomPermissionService.isHost(_ownerId, uid) &&
          !AdminService.isAdmin(uid) &&
          !_approvedSpeakerIds.contains(uid);
    }).toList();

    return List<Map<String, dynamic>>.generate(listeners.length, (index) {
      final participant = listeners[index];
      final uid = _participantIdentity(participant);
      return {
        'name': _participantName(participant), 'participant': participant,
        'color': _avatarColors[index % _avatarColors.length],
        'photoUrl': _photoCache[uid] ?? '',
      };
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _roomName = widget.room['name'] as String? ?? 'غرفة صوتية';
    _liveKitService = LiveKitService();
    _liveKitRoomService = LiveKitRoomService();
    _liveKitRoomService.addListener(_handleServiceChanged);
    _loadMyPhoto();
    _checkPermissions();
    _listenToStreams();
    unawaited(_connectToRoom());
  }

  Future<void> _checkPermissions() async {
    if (_roomId.isEmpty || _myUid.isEmpty) return;
    final canSpeak = await RoomPermissionService.canSpeak(_roomId, _ownerId, _myUid);
    final canManage = await RoomPermissionService.canManageRequests(_roomId, _ownerId, _myUid);
    if (mounted) {
      setState(() {
        _canSpeak = canSpeak;
        _isAdmin = canManage;
      });
    }
  }

  void _listenToStreams() {
    if (_roomId.isEmpty) return;

    _requestsSub = RoomPermissionService.micRequestsStream(_roomId).listen((snapshot) {
      if (!mounted) return;
      setState(() {
        _pendingRequests = snapshot.docs.map((doc) => {
          'userId': doc.id,
          'name': doc['name'] as String? ?? '',
          'photoUrl': doc['photoUrl'] as String? ?? '',
        }).toList();
        _micRequested = snapshot.docs.any((doc) => doc.id == _myUid);
      });
    });

    _speakersSub = RoomPermissionService.approvedSpeakersStream(_roomId).listen((snapshot) {
      if (!mounted) return;
      final newIds = snapshot.docs.map((doc) => doc.id).toSet();
      final wasApproved = !_approvedSpeakerIds.contains(_myUid) && newIds.contains(_myUid);
      setState(() {
        _approvedSpeakerIds = newIds;
        if (wasApproved || _hasHostPower) _canSpeak = true;
        if (newIds.contains(_myUid)) _micRequested = false;
      });
      if (wasApproved) {
        _addSystemMessage('تم قبولك على المايك! يمكنك التحدث الآن 🎙️');
      }
    });
  }

  Future<void> _loadMyPhoto() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _fetchUserPhoto(uid);
  }

  Future<void> _fetchUserPhoto(String uid) async {
    if (_photoCache.containsKey(uid)) return;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final photoUrl = doc.data()?['photoUrl'] as String? ?? '';
        if (photoUrl.isNotEmpty && mounted) setState(() => _photoCache[uid] = photoUrl);
      }
    } catch (_) {}
  }

  Future<void> _fetchParticipantPhotos() async {
    for (final participant in _participants) {
      final uid = _participantIdentity(participant);
      if (uid.isNotEmpty && !_photoCache.containsKey(uid)) await _fetchUserPhoto(uid);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _liveKitRoomService.removeListener(_handleServiceChanged);
    _liveKitService.dispose();
    _liveKitRoomService.dispose();
    _chatController.dispose();
    _chatScrollController.dispose();
    _requestsSub?.cancel();
    _speakersSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _liveKitRoomService.status == LiveKitRoomStatus.connected) {
      unawaited(_liveKitRoomService.refreshAudioState(reason: 'app-resumed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) { if (didPop) return; _showLeaveDialog(); },
      child: AnimatedBuilder(
        animation: _liveKitRoomService,
        builder: (context, _) {
          return Scaffold(backgroundColor: _bg, body: SafeArea(
              child: Directionality(textDirection: TextDirection.rtl, child: Column(children: [
                _buildHeader(),
                Expanded(child: SingleChildScrollView(physics: const BouncingScrollPhysics(),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const SizedBox(height: 16),
                      if (kDebugMode && _liveKitRoomService.status != LiveKitRoomStatus.connected)
                        _buildStatusBanner(),
                      const SizedBox(height: 12),
                      RoomMicSeats(seats: _micSeats, currentUserName: _myName, onSeatAction: _handleSeatAction),
                      const SizedBox(height: 18),
                      _buildListenersSection(),
                      const SizedBox(height: 14),
                      RoomChatSection(messages: _chatMessages, controller: _chatController,
                          scrollController: _chatScrollController, onSend: _sendMessage),
                      const SizedBox(height: 14),
                    ]))),
                _buildBottomBar(),
              ]))));
        },
      ),
    );
  }

  Widget _buildHeader() {
    final participantCount = _liveKitRoomService.participantCount;
    final ownerPhotoUrl = widget.room['ownerPhotoUrl'] as String? ?? '';
    final ownerName = widget.room['ownerName'] as String? ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: _surface, border: Border(bottom: BorderSide(color: _border.withValues(alpha: 0.5)))),
      child: Row(children: [
        GestureDetector(
          onTap: _isLeaving ? null : _showLeaveDialog,
          child: Container(width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 18)),
        ),
        const SizedBox(width: 10),
        Container(width: 36, height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _green.withValues(alpha: 0.4), width: 1.5)),
            child: ClipOval(child: ownerPhotoUrl.isNotEmpty
                ? Image.network(ownerPhotoUrl, width: 36, height: 36, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildInitial(ownerName, _green, 14))
                : _buildInitial(ownerName, _green, 14))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(_roomName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white), overflow: TextOverflow.ellipsis),
          if (ownerName.isNotEmpty) Text(ownerName, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.4))),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: _green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.people_rounded, size: 14, color: _green), const SizedBox(width: 5),
              Text('$participantCount', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _green))])),
        if (_isAdmin) ...[
          const SizedBox(width: 8),
          GestureDetector(onTap: _showRequestsSheet, child: Stack(children: [
            Container(width: 36, height: 36,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.front_hand_rounded, color: Colors.white54, size: 18)),
            if (_pendingRequests.isNotEmpty) Positioned(top: 0, right: 0,
                child: Container(width: 18, height: 18,
                    decoration: BoxDecoration(color: _red, shape: BoxShape.circle, border: Border.all(color: _surface, width: 2)),
                    child: Center(child: Text('${_pendingRequests.length}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white))))),
          ])),
        ],
        if (_hasHostPower) ...[const SizedBox(width: 8),
          GestureDetector(onTap: _showRoomSettings, child: Container(width: 36, height: 36,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.settings_rounded, color: Colors.white54, size: 18)))],
      ]),
    );
  }

  Widget _buildInitial(String name, Color color, double fontSize) {
    return Container(color: color.withValues(alpha: 0.15),
        child: Center(child: Text(name.isNotEmpty ? name[0] : '?', style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: color))));
  }

  Widget _buildStatusBanner() {
    final status = _liveKitRoomService.status;
    final errorMessage = _liveKitRoomService.errorMessage;
    final showRetry = status == LiveKitRoomStatus.disconnected && errorMessage != null && !_isLeaving;
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: (errorMessage == null ? _border : _red).withValues(alpha: 0.5))),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: _statusColor(status), shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Expanded(child: Text(errorMessage ?? _statusLabel(status),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: errorMessage == null ? Colors.white70 : Colors.white))),
              if (status == LiveKitRoomStatus.connecting) ...[const SizedBox(width: 10),
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _yellow))],
              if (showRetry) ...[const SizedBox(width: 10),
                TextButton(onPressed: _isRetrying ? null : _retryConnection,
                    style: TextButton.styleFrom(foregroundColor: _green, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: _isRetrying ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: _green))
                        : const Text('إعادة المحاولة'))],
            ])));
  }

  Widget _buildListenersSection() {
    final listeners = _listeners;
    if (listeners.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
        Icon(Icons.headphones_rounded, size: 14, color: Colors.white.withValues(alpha: 0.35)), const SizedBox(width: 6),
        Text('المستمعين', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.35))),
        const SizedBox(width: 6),
        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(5)),
            child: Text('${listeners.length}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.35))))])),
      const SizedBox(height: 10),
      SizedBox(height: 68, child: ListView.builder(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: listeners.length,
          itemBuilder: (ctx, index) {
            final listener = listeners[index]; final participant = listener['participant'] as Participant;
            final color = listener['color'] as Color; final name = listener['name'] as String;
            final photoUrl = listener['photoUrl'] as String? ?? '';
            return GestureDetector(
                onTap: () {
                  if (_hasHostPower) {
                    _showUserActions(participant, name, color);
                  } else {
                    _openParticipantProfile(participant, color);
                  }
                },
                child: Padding(padding: const EdgeInsets.only(left: 14), child: Column(children: [
                  Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle,
                      border: Border.all(color: color.withValues(alpha: 0.3))),
                      child: ClipOval(child: photoUrl.isNotEmpty
                          ? Image.network(photoUrl, width: 42, height: 42, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildInitial(name, color, 17))
                          : _buildInitial(name, color, 17))),
                  const SizedBox(height: 4),
                  Text(name, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.4))),
                ])));
          })),
    ]);
  }

  Widget _buildBottomBar() {
    final isConnected = _liveKitRoomService.status == LiveKitRoomStatus.connected && !_isLeaving;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: _surface, border: Border(top: BorderSide(color: _border.withValues(alpha: 0.5)))),
      child: Row(children: [
        if (_canSpeak)
          RoomControls(isMuted: !_liveKitRoomService.isMicEnabled, handRaised: _handRaised,
              onToggleMute: isConnected ? _liveKitRoomService.toggleMicrophone : () {}, onToggleHand: _toggleHandRaised)
        else
          GestureDetector(
            onTap: _micRequested ? _cancelMicRequest : _requestMic,
            child: Container(width: 38, height: 38,
                decoration: BoxDecoration(
                    color: _micRequested ? _yellow.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.06),
                    shape: BoxShape.circle,
                    border: Border.all(color: _micRequested ? _yellow.withValues(alpha: 0.3) : Colors.transparent, width: 1.5)),
                child: Icon(_micRequested ? Icons.front_hand_rounded : Icons.mic_rounded,
                    color: _micRequested ? _yellow : Colors.white54, size: 18)),
          ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 40,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(20)),
            child: TextField(controller: _chatController, style: const TextStyle(fontSize: 13, color: Colors.white70),
                decoration: InputDecoration(hintText: 'اكتب تعليق...', hintStyle: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.2)),
                    border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                onSubmitted: _sendMessage))),
        const SizedBox(width: 8),
        GestureDetector(onTap: () => _sendMessage(_chatController.text),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(color: _green, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, size: 18, color: Colors.white))),
      ]),
    );
  }

  // ─────────────────────────────────────────
  // قائمة إجراءات المشرف/الأدمن على مستخدم
  // ─────────────────────────────────────────
  void _showUserActions(Participant participant, String name, Color color) {
    final uid = _participantIdentity(participant);
    // لا تعرض قائمة على نفسك
    if (uid == _myUid) return;
    // لا تعرض قائمة على أدمن ثاني
    if (AdminService.isAdmin(uid)) {
      _openParticipantProfile(participant, color);
      return;
    }
    final isSpeaker = _approvedSpeakerIds.contains(uid);

    showModalBottomSheet<void>(
      context: context, backgroundColor: _surface, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: SafeArea(top: false,
          child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 18),
                // اسم المستخدم
                Row(children: [
                  Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle,
                      border: Border.all(color: color.withValues(alpha: 0.4))),
                      child: ClipOval(child: (_photoCache[uid] ?? '').isNotEmpty
                          ? Image.network(_photoCache[uid]!, width: 44, height: 44, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildInitial(name, color, 18))
                          : _buildInitial(name, color, 18))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
                ]),
                const SizedBox(height: 20),

                // عرض البروفايل
                _actionTile(Icons.person_rounded, 'عرض البروفايل', Colors.white70, () {
                  Navigator.pop(ctx);
                  _openParticipantProfile(participant, color);
                }),

                // إنزال من المايك
                if (isSpeaker) _actionTile(Icons.mic_off_rounded, 'إنزال من المايك', _yellow, () async {
                  Navigator.pop(ctx);
                  await RoomPermissionService.removeSpeaker(_roomId, uid);
                  _addSystemMessage('$name نزل من المايك');
                }),

                // طرد من الغرفة
                _actionTile(Icons.exit_to_app_rounded, 'طرد من الغرفة', _red, () {
                  Navigator.pop(ctx);
                  _showDurationPicker(
                    title: 'طرد $name من الغرفة',
                    onSelected: (duration) async {
                      await RoomPermissionService.kickUser(_roomId, uid, name, duration: duration);
                      final label = duration == null ? 'دائم' : duration.inDays == 1 ? 'يوم' : 'سنة';
                      _addSystemMessage('تم طرد $name ($label) 🚫');
                    },
                  );
                }),

                // حظر من التطبيق (للأدمن فقط)
                if (_isSuperAdmin) _actionTile(Icons.block_rounded, 'حظر من التطبيق', const Color(0xFFB71C1C), () {
                  Navigator.pop(ctx);
                  _showDurationPicker(
                    title: 'حظر $name من التطبيق',
                    onSelected: (duration) async {
                      await AdminService.banUser(uid, name, duration: duration);
                      final label = duration == null ? 'دائم' : duration.inDays == 1 ? 'يوم' : 'سنة';
                      _addSystemMessage('تم حظر $name من التطبيق ($label) ⛔');
                    },
                  );
                }),
              ])))),
    );
  }

  Widget _actionTile(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(icon, size: 20, color: color), const SizedBox(width: 12),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  void _showDurationPicker({required String title, required void Function(Duration? duration) onSelected}) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: _surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: SafeArea(top: false,
          child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 18),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 16),
                _durationTile('يوم واحد', Icons.today_rounded, _yellow, () {
                  Navigator.pop(ctx);
                  onSelected(const Duration(days: 1));
                }),
                _durationTile('سنة كاملة', Icons.calendar_month_rounded, Colors.orange, () {
                  Navigator.pop(ctx);
                  onSelected(const Duration(days: 365));
                }),
                _durationTile('دائم', Icons.block_rounded, _red, () {
                  Navigator.pop(ctx);
                  onSelected(null);
                }),
              ])))),
    );
  }

  Widget _durationTile(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(children: [
          Icon(icon, size: 20, color: color), const SizedBox(width: 12),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  Future<void> _requestMic() async {
    if (_roomId.isEmpty || _myUid.isEmpty) return;
    final photoUrl = _photoCache[_myUid] ?? '';
    await RoomPermissionService.requestMic(_roomId, _myUid, _myName, photoUrl);
    setState(() => _micRequested = true);
    _addSystemMessage('تم إرسال طلب المايك ⏳');
  }

  Future<void> _cancelMicRequest() async {
    if (_roomId.isEmpty || _myUid.isEmpty) return;
    await RoomPermissionService.cancelMicRequest(_roomId, _myUid);
    setState(() => _micRequested = false);
  }

  void _showRequestsSheet() {
    showModalBottomSheet<void>(context: context, backgroundColor: _surface, isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: SafeArea(top: false,
            child: Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 18),
                  const Text('طلبات المايك 🎙️', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 16),
                  if (_pendingRequests.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text('لا يوجد طلبات حالياً', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.4)))))
                  else ConstrainedBox(constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView.builder(shrinkWrap: true, itemCount: _pendingRequests.length,
                          itemBuilder: (context, index) {
                            final req = _pendingRequests[index];
                            final userId = req['userId'] as String;
                            final name = req['name'] as String;
                            final photoUrl = req['photoUrl'] as String;
                            return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(14)),
                                child: Row(children: [
                                  Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle,
                                      border: Border.all(color: _green.withValues(alpha: 0.3))),
                                      child: ClipOval(child: photoUrl.isNotEmpty
                                          ? Image.network(photoUrl, width: 40, height: 40, fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _buildInitial(name, _green, 16))
                                          : _buildInitial(name, _green, 16))),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
                                  GestureDetector(
                                      onTap: () async {
                                        await RoomPermissionService.approveSpeaker(_roomId, userId, name);
                                        _addSystemMessage('$name انضم للمايك 🎙️');
                                        if (ctx.mounted) Navigator.pop(ctx);
                                      },
                                      child: Container(width: 36, height: 36,
                                          decoration: BoxDecoration(color: _green.withValues(alpha: 0.15), shape: BoxShape.circle),
                                          child: const Icon(Icons.check_rounded, color: _green, size: 20))),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                      onTap: () async {
                                        await RoomPermissionService.rejectSpeaker(_roomId, userId);
                                        if (ctx.mounted) Navigator.pop(ctx);
                                      },
                                      child: Container(width: 36, height: 36,
                                          decoration: BoxDecoration(color: _red.withValues(alpha: 0.15), shape: BoxShape.circle),
                                          child: const Icon(Icons.close_rounded, color: _red, size: 20))),
                                ]));
                          })),
                ])))));
  }

  void _handleSeatAction(Map<String, dynamic> seat, SeatAction action) {
    final participant = seat['participant'] as Participant?;
    switch (action) {
      case SeatAction.viewProfile:
        if (participant != null) {
          if (_hasHostPower) {
            _showUserActions(participant, _participantName(participant), _avatarColorForParticipant(participant));
          } else {
            _openParticipantProfile(participant, _avatarColorForParticipant(participant));
          }
        }
        break;
      case SeatAction.stepDown:
        if (_canSpeak && !_hasHostPower) _removeMyselfFromMic();
        break;
      case SeatAction.requestMic:
      case SeatAction.sitDown:
        if (!_canSpeak && !_micRequested) _requestMic();
        break;
    }
  }

  Future<void> _removeMyselfFromMic() async {
    await RoomPermissionService.removeSpeaker(_roomId, _myUid);
    setState(() => _canSpeak = false);
    _addSystemMessage('نزلت من المايك');
  }

  // ─────────────────────────────────────────
  // الخروج — ينظّف كل شي
  // ─────────────────────────────────────────
  Future<void> _leaveRoom() async {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    // نظّف طلب المايك
    await RoomPermissionService.cancelMicRequest(_roomId, _myUid);
    // نظّف من المتحدثين (إلا الهوست والأدمن)
    if (_canSpeak && !_hasHostPower) {
      await RoomPermissionService.removeSpeaker(_roomId, _myUid);
    }
    // افصل لايف كيت
    await _liveKitRoomService.disconnect();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _connectToRoom() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { _liveKitRoomService.setDisconnectedError('You must be signed in.'); return; }
    final roomId = _roomId;
    final participantIdentity = user.uid.trim();
    final participantName = _myName.trim();
    if (roomId.isEmpty) { _liveKitRoomService.setDisconnectedError('Room ID is missing.'); return; }
    if (participantIdentity.isEmpty) { _liveKitRoomService.setDisconnectedError('User ID is missing.'); return; }
    if (participantName.isEmpty) { _liveKitRoomService.setDisconnectedError('User name is missing.'); return; }
    try {
      _liveKitRoomService.setConnecting();
      final joinResponse = await _liveKitService.joinRoom(roomId: roomId, userId: participantIdentity, userName: participantName);
      await _liveKitRoomService.connect(serverUrl: joinResponse.serverUrl, token: joinResponse.token);
    } on LiveKitJoinException catch (error, stackTrace) {
      debugPrint('LiveKit join failed: $error'); debugPrintStack(stackTrace: stackTrace);
      _liveKitRoomService.setDisconnectedError(error.message);
    } catch (error, stackTrace) {
      debugPrint('LiveKit join unexpected failure: $error'); debugPrintStack(stackTrace: stackTrace);
      _liveKitRoomService.setDisconnectedError('Failed to prepare the LiveKit connection.');
    }
    if (!mounted) return;
    setState(() => _isRetrying = false);
  }

  Future<void> _retryConnection() async { if (_isRetrying) return; setState(() => _isRetrying = true); await _connectToRoom(); }

  void _toggleHandRaised() { setState(() => _handRaised = !_handRaised);
  if (_handRaised) _addSystemMessage('$_myName رفع يده ✋'); }

  void _sendMessage(String text) { if (text.trim().isEmpty) return;
  setState(() { _chatMessages.add({'type': 'user', 'name': _myName, 'text': text.trim()}); _chatController.clear(); }); _scrollChatDown(); }

  void _addSystemMessage(String text) { setState(() => _chatMessages.add({'type': 'system', 'text': text})); _scrollChatDown(); }

  void _scrollChatDown() { Future.delayed(const Duration(milliseconds: 100), () {
    if (_chatScrollController.hasClients) _chatScrollController.animateTo(
        _chatScrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut); }); }

  void _handleServiceChanged() {
    if (!mounted) return;
    if (_isRetrying && _liveKitRoomService.status != LiveKitRoomStatus.connecting) setState(() => _isRetrying = false);
    final errorMessage = _liveKitRoomService.errorMessage;
    if (errorMessage != null && errorMessage != _lastErrorShown) {
      _lastErrorShown = errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
    if (_liveKitRoomService.status == LiveKitRoomStatus.connected) {
      _lastErrorShown = null; _printFirebaseUserInfoOnce();
      unawaited(_fetchParticipantPhotos());
    }
  }

  void _printFirebaseUserInfoOnce() { if (_didPrintFirebaseUser) return;
  final user = FirebaseAuth.instance.currentUser; if (user == null) return;
  _didPrintFirebaseUser = true; debugPrint('Firebase UID: ${user.uid}'); }

  void _openParticipantProfile(Participant participant, Color color) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserProfileScreen(
        userId: _participantIdentity(participant), userName: _participantName(participant), userColor: color))); }

  Future<void> _showRoomSettings() async {
    final nameController = TextEditingController(text: _roomName);
    await showModalBottomSheet<void>(context: context, backgroundColor: _surface, isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              const Text('إعدادات الغرفة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 20),
              Text('اسم الغرفة', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 8),
              TextField(controller: nameController, style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(hintText: 'اكتب اسم غرفتك', hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                      filled: true, fillColor: _bg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 48, child: ElevatedButton(
                  onPressed: () async { final newName = nameController.text.trim(); if (newName.isEmpty) return;
                  final roomId = _roomId; if (roomId.isNotEmpty) await FirebaseFirestore.instance.collection('user_rooms').doc(roomId).update({'name': newName});
                  if (!mounted || !ctx.mounted) return; setState(() => _roomName = newName); Navigator.pop(ctx); },
                  style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                  child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)))),
            ]))));
    nameController.dispose();
  }

  void _showLeaveDialog() {
    showDialog<void>(context: context, builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
        backgroundColor: _surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('مغادرة الغرفة؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        content: Text('هل تريد الخروج من الغرفة؟', style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.6))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('البقاء', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
          TextButton(onPressed: () { Navigator.pop(ctx); _leaveRoom(); },
              child: const Text('خروج', style: TextStyle(color: _red, fontWeight: FontWeight.w700))),
        ])));
  }

  void _showInfoSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), backgroundColor: _yellow,
        behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))); }

  String _participantName(Participant participant) {
    final name = participant.name.trim(); if (name.isNotEmpty) return name;
    final identity = participant.identity.trim(); if (identity.isNotEmpty) return identity;
    return participant is LocalParticipant ? _myName : 'مشارك'; }

  String _participantIdentity(Participant participant) {
    final identity = participant.identity.trim(); if (identity.isNotEmpty) return identity; return participant.sid; }

  Color _avatarColorForParticipant(Participant participant) {
    final index = _participants.indexOf(participant); if (index < 0) return _avatarColors.first;
    return _avatarColors[index % _avatarColors.length]; }

  String _statusLabel(LiveKitRoomStatus status) { switch (status) {
    case LiveKitRoomStatus.idle: return 'جاهز للاتصال';
    case LiveKitRoomStatus.connecting: return 'جاري الاتصال...';
    case LiveKitRoomStatus.connected: return 'متصل بالغرفة الصوتية';
    case LiveKitRoomStatus.reconnecting: return 'جاري إعادة الاتصال...';
    case LiveKitRoomStatus.disconnected: return 'تم قطع الاتصال'; } }

  Color _statusColor(LiveKitRoomStatus status) { switch (status) {
    case LiveKitRoomStatus.connected: return _green;
    case LiveKitRoomStatus.connecting: return _yellow;
    case LiveKitRoomStatus.reconnecting: return _yellow;
    case LiveKitRoomStatus.disconnected: return _red;
    case LiveKitRoomStatus.idle: return Colors.white54; } }
}
