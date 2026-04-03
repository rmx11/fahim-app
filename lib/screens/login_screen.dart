import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:crypto/crypto.dart';
import '../l10n/app_localizations.dart';
import '../services/admin_service.dart';
import '../services/user_room_service.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (c, a, s) => const MainScreen(),
        transitionsBuilder: (c, a, s, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  /// يتشيّك هل المستخدم محظور — لو محظور يسجّل خروج ويعرض رسالة
  Future<bool> _checkBanAndProceed() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    final banned = await AdminService.isUserBanned(uid);
    if (banned) {
      await _auth.signOut();
      if (mounted) {
        showDialog<void>(
          context: context, barrierDismissible: false,
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(children: [
                Icon(Icons.block_rounded, color: Colors.red, size: 28),
                SizedBox(width: 10),
                Text('تم حظرك', style: TextStyle(fontWeight: FontWeight.w700)),
              ]),
              content: const Text('تم حظرك من استخدام التطبيق.\nتواصل مع الدعم إذا كنت تعتقد أن هذا خطأ.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('حسناً', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        );
      }
      setState(() => _isLoading = false);
      return true; // محظور
    }
    return false; // مو محظور
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  Future<void> _signInWithApple() async {
    setState(() => _isLoading = true);
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);
      final ac = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: nonce,
      );
      if (ac.identityToken == null) { setState(() => _isLoading = false); return; }
      final oc = OAuthProvider('apple.com').credential(idToken: ac.identityToken, rawNonce: rawNonce, accessToken: ac.authorizationCode);
      final uc = await _auth.signInWithCredential(oc);
      if (ac.givenName != null) {
        await uc.user?.updateDisplayName('${ac.givenName} ${ac.familyName ?? ''}'.trim());
      }
      // شيك الحظر
      if (await _checkBanAndProceed()) return;
      await UserRoomService.ensureRoomExists();
      _goToHome();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppLocalizations.of(context)!.loginFailed}: $e')));
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
      final gu = await googleSignIn.signIn();
      if (gu == null) { setState(() => _isLoading = false); return; }
      final ga = await gu.authentication;
      await _auth.signInWithCredential(GoogleAuthProvider.credential(accessToken: ga.accessToken, idToken: ga.idToken));
      // شيك الحظر
      if (await _checkBanAndProceed()) return;
      await UserRoomService.ensureRoomExists();
      _goToHome();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppLocalizations.of(context)!.loginFailed}: $e')));
      }
    }
  }

  void _signInWithPhone() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
        builder: (_) => const _PhoneAuthSheet()).then((s) async {
      if (s == true) {
        setState(() => _isLoading = true);
        if (await _checkBanAndProceed()) return;
        _goToHome();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    const Color(0xFF1B6B4A).withValues(alpha: 0.15),
                    const Color(0xFF1B6B4A).withValues(alpha: 0.05),
                  ]),
                  shape: BoxShape.circle,
                ),
                child: const Center(child: Text('🐝', style: TextStyle(fontSize: 56))),
              ),
              const SizedBox(height: 24),
              const Text('TalkBee', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1B6B4A))),
              const SizedBox(height: 8),
              Text(t.learnEnglishEasy, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
              const Spacer(flex: 2),
              SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
                  onPressed: _isLoading ? null : _signInWithApple,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.apple, size: 28), const SizedBox(width: 12),
                    Text(t.signInApple, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))]))),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, height: 56, child: OutlinedButton(
                  onPressed: _isLoading ? null : _signInWithGoogle,
                  style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _isLoading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.g_mobiledata, size: 28, color: Colors.red), const SizedBox(width: 12),
                    Text(t.signInGoogle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)))]))),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
                  onPressed: _isLoading ? null : _signInWithPhone,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B6B4A), foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.phone, size: 22), const SizedBox(width: 12),
                    Text(t.signInPhone, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))]))),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneAuthSheet extends StatefulWidget {
  const _PhoneAuthSheet();
  @override
  State<_PhoneAuthSheet> createState() => _PhoneAuthSheetState();
}

class _PhoneAuthSheetState extends State<_PhoneAuthSheet> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _phoneC = TextEditingController();
  final TextEditingController _otpC = TextEditingController();
  bool _codeSent = false, _isLoading = false;
  String _vId = '';

  Future<void> _sendCode() async {
    final p = _phoneC.text.trim(); if (p.isEmpty) return;
    setState(() => _isLoading = true);
    await _auth.verifyPhoneNumber(phoneNumber: p.startsWith('+') ? p : '+966$p',
        verificationCompleted: (c) async { await _auth.signInWithCredential(c); await UserRoomService.ensureRoomExists(); if (mounted) Navigator.pop(context, true); },
        verificationFailed: (e) { setState(() => _isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${AppLocalizations.of(context)!.loginFailed}: ${e.message}'))); },
        codeSent: (id, _) => setState(() { _vId = id; _codeSent = true; _isLoading = false; }),
        codeAutoRetrievalTimeout: (id) => _vId = id);
  }

  Future<void> _verifyCode() async {
    final otp = _otpC.text.trim(); if (otp.isEmpty) return;
    setState(() => _isLoading = true);
    try { await _auth.signInWithCredential(PhoneAuthProvider.credential(verificationId: _vId, smsCode: otp));
    await UserRoomService.ensureRoomExists(); if (mounted) Navigator.pop(context, true);
    } catch (_) { setState(() => _isLoading = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.wrongOtp))); }
  }

  @override
  void dispose() { _phoneC.dispose(); _otpC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          Text(_codeSent ? t.enterOtp : t.enterPhone, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          Text(_codeSent ? t.sentCode : t.willSendCode, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
          const SizedBox(height: 24),
          if (!_codeSent) TextField(controller: _phoneC, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
              decoration: InputDecoration(hintText: '5XXXXXXXX', prefixText: '+966 ', prefixStyle: const TextStyle(fontSize: 16, color: Color(0xFF1A1A1A)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1B6B4A), width: 2)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)))
          else TextField(controller: _otpC, keyboardType: TextInputType.number, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8), maxLength: 6,
              decoration: InputDecoration(hintText: '000000', counterText: '',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1B6B4A), width: 2)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: _isLoading ? null : (_codeSent ? _verifyCode : _sendCode),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B6B4A), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
              child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(_codeSent ? t.verify : t.sendCode, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
        ]));
  }
}
