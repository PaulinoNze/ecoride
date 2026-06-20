import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      auth.isAuth ? '/home' : '/onboarding',
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: Stack(children: [
        // Background circles
        Positioned(top: -60, right: -60,
          child: Container(width: 220, height: 220,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              shape: BoxShape.circle,
            ))),
        Positioned(bottom: 80, left: -80,
          child: Container(width: 280, height: 280,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ))),

        Center(child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Leaf icon
              // Leaf icon / Logo
              const EcoLogo(size: 88, color: Colors.white),
              const SizedBox(height: 24),
              const Text('EcoRide',
                style: TextStyle(fontFamily: 'Inter', fontSize: 38,
                  fontWeight: FontWeight.w800, color: Colors.white,
                  letterSpacing: -1)),
              const SizedBox(height: 8),
              Text('Move green. Move free.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                  fontStyle: FontStyle.italic)),
            ]),
          ),
        )),

        // Bottom loader
        Positioned(bottom: 48, left: 0, right: 0,
          child: FadeTransition(opacity: _fade,
            child: Column(children: [
              SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white.withOpacity(0.6), strokeWidth: 2)),
            ]))),
      ]),
    );
  }
}
