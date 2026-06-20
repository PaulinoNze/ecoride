import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form        = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  bool _obscure  = true;
  bool _obscure2 = true;
  bool _agreed   = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose(); _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the Terms of Service')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _nameCtrl.text.trim(), _emailCtrl.text.trim(),
      _passCtrl.text, _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Registration failed'),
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
          const SizedBox(height: 16),
          const EcoLogo(size: 56, color: AppTheme.primary),
          const SizedBox(height: 10),
          const Text('EcoRide', style: TextStyle(
            fontFamily: 'Inter', fontSize: 24, fontWeight: FontWeight.w800,
            color: AppTheme.primary)),
          const SizedBox(height: 3),
          const Text('Join the Eco-Journey and change the way you move.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),

          const SizedBox(height: 22),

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
              _field('Full Name', _nameCtrl, Icons.person_outline,
                hint: 'Alex Green',
                validator: (v) => (v?.trim().length ?? 0) < 2 ? 'Name too short' : null),
              const SizedBox(height: 14),
              _field('Email Address', _emailCtrl, Icons.email_outlined,
                hint: 'alex@example.com', type: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@') ? 'Valid email required' : null),
              const SizedBox(height: 14),
              _field('Phone (optional)', _phoneCtrl, Icons.phone_outlined,
                hint: '+212 6XX XXX XXX', type: TextInputType.phone),
              const SizedBox(height: 14),
              _passField('Password', _passCtrl, _obscure,
                () => setState(() => _obscure = !_obscure),
                validator: (v) {
                  if ((v?.length ?? 0) < 8) return 'Min 8 characters';
                  if (!RegExp(r'[A-Z]').hasMatch(v!)) return 'Need 1 uppercase';
                  if (!RegExp(r'[0-9]').hasMatch(v)) return 'Need 1 digit';
                  return null;
                }),
              const SizedBox(height: 14),
              _passField('Confirm Password', _confirmCtrl, _obscure2,
                () => setState(() => _obscure2 = !_obscure2),
                validator: (v) => v != _passCtrl.text ? 'Passwords do not match' : null),
              const SizedBox(height: 16),

              Row(children: [
                Checkbox(
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  activeColor: AppTheme.primary,
                ),
                Expanded(child: RichText(text: const TextSpan(
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted),
                  children: [
                    TextSpan(text: 'I agree to the '),
                    TextSpan(text: 'Terms of Service', style: TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' and '),
                    TextSpan(text: 'Privacy Policy', style: TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.w600)),
                    TextSpan(text: '.'),
                  ],
                ))),
              ]),
              const SizedBox(height: 18),

              PrimaryButton(
                label: 'Create Account →',
                onTap: _submit,
                loading: auth.loading,
              ),
              const SizedBox(height: 16),

              Row(children: [
                Expanded(child: Divider(color: Colors.grey[200])),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('OR SIGN UP WITH',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 10,
                      color: Colors.grey[400], letterSpacing: 1))),
                Expanded(child: Divider(color: Colors.grey[200])),
              ]),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 46),
                  side: BorderSide(color: Colors.grey[200]!, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  foregroundColor: AppTheme.textDark,
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('G', style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                    fontWeight: FontWeight.w800, color: Colors.blue)),
                  SizedBox(width: 10),
                  Text('Sign up with Google',
                    style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500,
                      color: AppTheme.textDark)),
                ]),
              ),
            ]),
          ),

          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text("Already have an account? ",
              style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, '/login'),
              child: const Text('Log in', style: TextStyle(
                fontFamily: 'Inter', fontSize: 13,
                fontWeight: FontWeight.w700, color: AppTheme.primary)),
            ),
          ]),
          const SizedBox(height: 24),
        ])),
      )),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {
    String? hint, TextInputType? type, String? Function(String?)? validator,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(
        fontFamily: 'Inter', fontSize: 12,
        fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl, keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, size: 18, color: AppTheme.textMuted),
        ),
        validator: validator,
      ),
    ]);
  }

  Widget _passField(String label, TextEditingController ctrl,
      bool obscure, VoidCallback toggle, {String? Function(String?)? validator}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(
        fontFamily: 'Inter', fontSize: 12,
        fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl, obscureText: obscure,
        decoration: InputDecoration(
          hintText: '••••••••',
          prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppTheme.textMuted),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 18, color: AppTheme.textMuted),
            onPressed: toggle,
          ),
        ),
        validator: validator,
      ),
    ]);
  }
}
