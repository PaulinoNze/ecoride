import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController(text: 'user@ecoride.ma');
  final _passwordCtrl = TextEditingController(text: 'User123!');
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose(); _passwordCtrl.dispose(); super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Login failed'),
          backgroundColor: AppTheme.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _form, child: Column(children: [
          const SizedBox(height: 24),

          // Logo + title
          const EcoLogo(size: 60, color: AppTheme.primary),
          const SizedBox(height: 14),
          const Text('EcoRide', style: TextStyle(
            fontFamily: 'Inter', fontSize: 26, fontWeight: FontWeight.w800,
            color: AppTheme.primary)),
          const SizedBox(height: 4),
          const Text('Join the Eco-Journey and change the way you move.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),

          const SizedBox(height: 28),

          // Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.divider, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Welcome Back', style: TextStyle(
                fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const SizedBox(height: 4),
              const Text('Enter your details to resume your eco-journey.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),
              const SizedBox(height: 24),

              // Email
              const Text('Email Address', style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'alex@greenmail.com',
                  prefixIcon: Icon(Icons.email_outlined, size: 18, color: AppTheme.textMuted),
                ),
                validator: (v) => v == null || !v.contains('@') ? 'Valid email required' : null,
              ),
              const SizedBox(height: 14),

              // Password
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Password', style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                GestureDetector(
                  onTap: () {},
                  child: const Text('Forgot?', style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                ),
              ]),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppTheme.textMuted),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: AppTheme.textMuted),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v?.length ?? 0) < 6 ? 'Password too short' : null,
              ),
              const SizedBox(height: 20),

              PrimaryButton(label: 'Log in', onTap: _submit, loading: auth.loading),
              const SizedBox(height: 16),

              Row(children: [
                Expanded(child: Divider(color: Colors.grey[200])),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or continue with', style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: Colors.grey[400]))),
                Expanded(child: Divider(color: Colors.grey[200])),
              ]),
              const SizedBox(height: 16),

              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: BorderSide(color: Colors.grey[200]!, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  foregroundColor: AppTheme.textDark,
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('G', style: TextStyle(fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.blue)),
                  SizedBox(width: 10),
                  Text('Continue with Google', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: AppTheme.textDark)),
                ]),
              ),
            ]),
          ),

          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text("New to EcoRide? ", style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, '/register'),
              child: const Text('Create account', style: TextStyle(
                fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
            ),
          ]),

          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.eco_outlined, size: 14, color: Colors.grey[400]),
            const SizedBox(width: 6),
            Text('Powered by Clean Energy Solutions',
              style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: Colors.grey[400])),
          ]),
        ])),
      )),
    );
  }
}
