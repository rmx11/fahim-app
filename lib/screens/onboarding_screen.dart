import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/falcon_mascot.dart';
import "main_screen.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final _pages = const [
    _OnboardingPage(
      falconMood: 'happy',
      falconMessage: 'مرحباً! أنا صقر، مرشدك لتعلّم الإنجليزية!',
      title: 'تعلّم الإنجليزية',
      subtitle: 'من الكلمات إلى المحادثات، خطوة بخطوة مع صقر!',
      bgEmoji: '🌟',
    ),
    _OnboardingPage(
      falconMood: 'cheering',
      falconMessage: 'كل درس مغامرة جديدة! يلا!',
      title: 'مسار تعليمي ممتع',
      subtitle: 'اتبع المسار، أكمل الدروس، واجتز الاختبارات لفتح مستويات جديدة!',
      bgEmoji: '🎯',
    ),
    _OnboardingPage(
      falconMood: 'cheering',
      falconMessage: 'اجمع النقاط واختبر نفسك! 💪',
      title: 'اختبارات وتحديات',
      subtitle:
          'اختبر مهاراتك في نهاية كل مستوى واحصل على الكأس الذهبية!',
      bgEmoji: '🏆',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasOnboarded', true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _finishOnboarding,
                  child: Text(
                    'تخطي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) =>
                    setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Background emoji
                        Text(
                          page.bgEmoji,
                          style: const TextStyle(fontSize: 48),
                        ),
                        const SizedBox(height: 24),

                        // Falcon
                        FalconMascot(
                          size: 110,
                          mood: page.falconMood,
                          speechText: page.falconMessage,
                        ),

                        const SizedBox(height: 32),

                        // Title
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Subtitle
                        Text(
                          page.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Dots + Button
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Page dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? (isDark
                                  ? const Color(0xFF66BB6A)
                                  : const Color(0xFF1B5E20))
                              : Colors.grey.shade300,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 24),

                  // Next / Start button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'يلا نبدأ! 🚀'
                            : 'التالي',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String falconMood;
  final String falconMessage;
  final String title;
  final String subtitle;
  final String bgEmoji;

  const _OnboardingPage({
    required this.falconMood,
    required this.falconMessage,
    required this.title,
    required this.subtitle,
    required this.bgEmoji,
  });
}
