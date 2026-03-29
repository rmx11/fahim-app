// ============================================================
// Fahim App — Community Tab (الغرف + الرسائل)
// lib/screens/community_tab.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rooms_tab.dart';
import 'messages_tab.dart';

class CommunityTab extends StatefulWidget {
  const CommunityTab({super.key});

  @override
  State<CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<CommunityTab> with SingleTickerProviderStateMixin {
  static const _bg      = Color(0xFF080E1A);
  static const _surface = Color(0xFF111827);
  static const _border  = Color(0xFF1F2937);
  static const _green   = Color(0xFF0D9B5C);
  static const _blue    = Color(0xFF1565C0);

  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _currentIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
              const SizedBox(height: 12),
              _buildHeader(),
              const SizedBox(height: 14),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const BouncingScrollPhysics(),
                  children: const [
                    RoomsTab(),
                    MessagesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // أيقونة
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              _currentIndex == 0 ? Icons.mic_rounded : Icons.chat_rounded,
              color: _green, size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // العنوان
          Expanded(
            child: Text(
              _currentIndex == 0 ? 'الغرف الصوتية' : 'الرسائل',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          // التبويبات الفرعية
          _buildSubTabs(),
        ],
      ),
    );
  }

  Widget _buildSubTabs() {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _subTab(0, Icons.mic_rounded, 'غرف'),
          _subTab(1, Icons.chat_bubble_rounded, 'رسائل'),
        ],
      ),
    );
  }

  Widget _subTab(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () => _tabController.animateTo(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isActive ? _green : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14,
                color: isActive ? Colors.white : Colors.white38),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? Colors.white : Colors.white38,
                )),
          ],
        ),
      ),
    );
  }
}
