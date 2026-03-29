import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/falcon_mascot.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final progress = context.watch<ProgressProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile section
            Center(
              child: Column(
                children: [
                  const FalconMascot(size: 80, mood: 'happy', animate: false),
                  const SizedBox(height: 12),
                  Text(
                    'متعلم الإنجليزية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bolt, color: Colors.amber, size: 20),
                      Text(
                        ' ${progress.totalXP} XP',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: Colors.amber.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text('🔥', style: TextStyle(fontSize: 16)),
                      Text(
                        ' ${progress.streak} يوم',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: Colors.deepOrange.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── Appearance Section ──
            _SectionTitle(title: 'المظهر', isDark: isDark),
            const SizedBox(height: 12),
            _SettingsCard(
              isDark: isDark,
              child: SwitchListTile(
                title: const Text(
                  'الوضع الليلي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  themeProvider.isDarkMode ? 'مفعّل' : 'معطّل',
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                secondary: Icon(
                  themeProvider.isDarkMode
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: themeProvider.isDarkMode
                      ? Colors.amber
                      : const Color(0xFFFF8F00),
                ),
                value: themeProvider.isDarkMode,
                onChanged: (_) => themeProvider.toggleTheme(),
                activeColor: const Color(0xFF66BB6A),
              ),
            ),

            const SizedBox(height: 24),

            // ── Progress Section ──
            _SectionTitle(title: 'التقدم', isDark: isDark),
            const SizedBox(height: 12),
            _SettingsCard(
              isDark: isDark,
              child: Column(
                children: [
                  _ProgressRow(
                    label: 'المستوى A1 - المبتدئ',
                    isUnlocked: true,
                    isPassed: progress.isTestPassed('A1'),
                    progress: progress.levelProgress('A1'),
                    color: const Color(0xFF43A047),
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'المستوى A2 - الأساسي',
                    isUnlocked: progress.isLevelUnlocked('A2'),
                    isPassed: progress.isTestPassed('A2'),
                    progress: progress.levelProgress('A2'),
                    color: const Color(0xFF1E88E5),
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'المستوى B1 - المتوسط',
                    isUnlocked: progress.isLevelUnlocked('B1'),
                    isPassed: progress.isTestPassed('B1'),
                    progress: progress.levelProgress('B1'),
                    color: const Color(0xFF8E24AA),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── About Section ──
            _SectionTitle(title: 'حول التطبيق', isDark: isDark),
            const SizedBox(height: 12),
            _SettingsCard(
              isDark: isDark,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text(
                      'الإصدار',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                    trailing: Text(
                      '2.0.0',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: const Text(
                      'قيّم التطبيق',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: Open App Store rating
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: const Text(
                      'شارك التطبيق',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: Share app
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionTitle({required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: isDark ? const Color(0xFF66BB6A) : const Color(0xFF1B5E20),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _SettingsCard({required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final bool isUnlocked;
  final bool isPassed;
  final double progress;
  final Color color;

  const _ProgressRow({
    required this.label,
    required this.isUnlocked,
    required this.isPassed,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        isUnlocked
            ? isPassed
                ? Icons.check_circle
                : Icons.radio_button_checked
            : Icons.lock,
        color: isUnlocked ? color : Colors.grey,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w600,
          color: isUnlocked ? null : Colors.grey,
        ),
      ),
      subtitle: isUnlocked
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )
          : const Text('مقفل', style: TextStyle(fontFamily: 'Cairo')),
      trailing: isPassed
          ? const Text('🏆', style: TextStyle(fontSize: 20))
          : Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: isUnlocked ? color : Colors.grey,
              ),
            ),
    );
  }
}
