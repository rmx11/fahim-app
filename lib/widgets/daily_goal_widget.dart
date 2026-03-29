import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/progress_provider.dart';

class DailyGoalWidget extends StatefulWidget {
  const DailyGoalWidget({super.key});

  @override
  State<DailyGoalWidget> createState() => _DailyGoalWidgetState();
}

class _DailyGoalWidgetState extends State<DailyGoalWidget> {
  int _dailyTarget = 3; // lessons per day
  int _todayCompleted = 0;
  String _lastDate = '';

  @override
  void initState() {
    super.initState();
    _loadDailyProgress();
  }

  Future<void> _loadDailyProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final savedDate = prefs.getString('daily_date') ?? '';
    
    if (savedDate != today) {
      // New day, reset counter
      await prefs.setString('daily_date', today);
      await prefs.setInt('daily_completed', 0);
      setState(() {
        _todayCompleted = 0;
        _lastDate = today;
      });
    } else {
      setState(() {
        _todayCompleted = prefs.getInt('daily_completed') ?? 0;
        _lastDate = savedDate;
      });
    }
    _dailyTarget = prefs.getInt('daily_target') ?? 3;
  }

  double get _progress =>
      (_todayCompleted / _dailyTarget).clamp(0.0, 1.0);

  bool get _goalAchieved => _todayCompleted >= _dailyTarget;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _goalAchieved
              ? Colors.amber.withOpacity(0.4)
              : isDark
                  ? Colors.grey.shade800
                  : Colors.grey.shade200,
        ),
        boxShadow: [
          if (_goalAchieved)
            BoxShadow(
              color: Colors.amber.withOpacity(0.1),
              blurRadius: 8,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Row(
        children: [
          // Circular progress
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 5,
                  backgroundColor: isDark
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _goalAchieved
                        ? Colors.amber
                        : isDark
                            ? const Color(0xFF66BB6A)
                            : const Color(0xFF1B5E20),
                  ),
                ),
                Center(
                  child: _goalAchieved
                      ? const Text('🎯', style: TextStyle(fontSize: 20))
                      : Text(
                          '$_todayCompleted',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF212121),
                          ),
                        ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _goalAchieved
                      ? 'أنجزت هدف اليوم! 🎉'
                      : 'هدف اليوم',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _goalAchieved
                        ? Colors.amber.shade800
                        : (isDark ? Colors.white : const Color(0xFF212121)),
                  ),
                ),
                Text(
                  _goalAchieved
                      ? 'ممتاز! واصل التعلم لمزيد من النقاط'
                      : 'أكمل $_dailyTarget دروس اليوم',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Call this when a lesson is completed
  static Future<void> incrementDaily() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final savedDate = prefs.getString('daily_date') ?? '';

    if (savedDate != today) {
      await prefs.setString('daily_date', today);
      await prefs.setInt('daily_completed', 1);
    } else {
      final current = prefs.getInt('daily_completed') ?? 0;
      await prefs.setInt('daily_completed', current + 1);
    }
  }
}
