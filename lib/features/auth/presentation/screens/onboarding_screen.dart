import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  final _pages = const [
    _OnboardPage(emoji: '🛴', title: 'Ride Green', sub: 'Unlock the nearest electric scooter and zip through the city — zero emissions, zero hassle.'),
    _OnboardPage(emoji: '🗺️', title: 'Find Scooters Nearby', sub: 'Our live map shows every available scooter around you in real time. Just tap and go.'),
    _OnboardPage(emoji: '🌱', title: 'Track Your Impact', sub: 'Every ride saves CO₂. Watch your green stats grow and earn Eco-Warrior rewards.'),
  ];

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primary,
              Color(0xFF1B3C02), // Deep premium forest-green
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(child: Column(children: [
          // Skip Button
          Padding(
            padding: const EdgeInsets.only(top: 8.0, right: 16.0),
            child: Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withOpacity(0.85),
                  backgroundColor: Colors.white.withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: Colors.white.withOpacity(0.15)),
                  ),
                ),
                child: const Text('Skip', style: TextStyle(
                  fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13,
                )),
              ),
            ),
          ),

          // Pages
          Expanded(child: PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: _pages.length,
            itemBuilder: (_, i) => _pages[i],
          )),

          // Dots
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _page == i ? 24 : 6, height: 6,
              decoration: BoxDecoration(
                color: _page == i ? Colors.white : Colors.white.withOpacity(0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ))),

          const SizedBox(height: 32),

          // Buttons
          Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Column(children: [
            PrimaryButton(
              label: _page == _pages.length - 1 ? 'Get Started →' : 'Next →',
              bg: Colors.white,
              fg: AppTheme.primary,
              onTap: () {
                if (_page == _pages.length - 1) {
                  Navigator.pushReplacementNamed(context, '/register');
                } else {
                  _ctrl.nextPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            OutlineButton2(
              label: 'Already have an account? Sign In',
              color: Colors.white,
              onTap: () => Navigator.pushReplacementNamed(context, '/login'),
            ),
          ])),

          const SizedBox(height: 28),
        ])),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final String emoji, title, sub;
  const _OnboardPage({required this.emoji, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 32), child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Glassmorphic emoji container
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 24,
                spreadRadius: 2,
              )
            ],
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 64)),
          ),
        ),
        const SizedBox(height: 40),
        Text(title, style: const TextStyle(
          fontFamily: 'Inter', fontSize: 28, fontWeight: FontWeight.w800,
          color: Colors.white, letterSpacing: -0.5),
          textAlign: TextAlign.center),
        const SizedBox(height: 14),
        Text(sub, style: TextStyle(
          fontFamily: 'Inter', fontSize: 15, color: Colors.white.withOpacity(0.82),
          height: 1.5), textAlign: TextAlign.center),
      ],
    ));
  }
}
