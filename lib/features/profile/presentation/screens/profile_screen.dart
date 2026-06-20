import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../rental/presentation/providers/rental_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final rp   = context.watch<RentalProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('EcoRide'),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 12),
            child: user != null
              ? CircleAvatar(radius: 16, backgroundColor: AppTheme.primarySurface,
                  child: Text(user.initials, style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 12,
                    fontWeight: FontWeight.w700, color: AppTheme.primary)))
              : const SizedBox.shrink()),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [

        // ── Avatar & name ─────────────────────────────────────────────
        Center(child: Column(children: [
          Stack(children: [
            Container(
              width: 86, height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primary, width: 3),
                color: AppTheme.primarySurface,
              ),
              child: Center(child: Text(user?.initials ?? '?',
                style: const TextStyle(fontFamily: 'Inter', fontSize: 28,
                  fontWeight: FontWeight.w800, color: AppTheme.primary))),
            ),
            Positioned(bottom: 2, right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('LVL ${user?.ecoLevel ?? 1}',
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 9,
                    fontWeight: FontWeight.w800, color: Colors.white)),
              )),
          ]),
          const SizedBox(height: 10),
          Text(user?.fullName ?? 'Loading…', style: const TextStyle(
            fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w800,
            color: AppTheme.textDark)),
          const SizedBox(height: 3),
          Text(user?.ecoTitle ?? '', style: const TextStyle(
            fontFamily: 'Inter', fontSize: 12, color: AppTheme.primary,
            fontWeight: FontWeight.w600)),
        ])),
        const SizedBox(height: 20),

        // ── Eco stats ─────────────────────────────────────────────────
        Row(children: [
          Expanded(child: EcoStatCard(
            label: 'CO₂ SAVED',
            value: (user?.co2Saved ?? 0).toStringAsFixed(1),
            unit: 'kg',
            bg: AppTheme.primary,
          )),
          const SizedBox(width: 10),
          Expanded(child: EcoStatCard(
            label: 'GREEN KM',
            value: (user?.greenKm ?? 0).toStringAsFixed(0),
            unit: 'km',
            bg: AppTheme.primaryLight,
          )),
          const SizedBox(width: 10),
          Expanded(child: EcoStatCard(
            label: 'BADGES',
            value: '${user?.ecoLevel ?? 1 + 3}',
            unit: '🏅',
            bg: AppTheme.primaryMedium,
          )),
        ]),
        const SizedBox(height: 14),

        // ── Total trips mini stat ─────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _MiniStat('Total Trips', '${rp.rentals.length}'),
              _Divider(),
              _MiniStat('Distance', '${rp.totalKm.toStringAsFixed(0)} km'),
              _Divider(),
              _MiniStat('Eco Rating', '⭐ ${user?.ecoRating.toStringAsFixed(1) ?? "5.0"}'),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Invite banner ─────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Invite a friend', style: TextStyle(
                fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700,
                color: Colors.white)),
              const SizedBox(height: 4),
              Text('Get 5 free green credits for every referral.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                  color: Colors.white.withOpacity(0.85))),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Refer Now', style: TextStyle(
                  fontFamily: 'Inter', fontSize: 12,
                  fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ])),
            const SizedBox(width: 12),
            const Text('🌱', style: TextStyle(fontSize: 44)),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Settings ──────────────────────────────────────────────────
        const Text('SETTINGS', style: TextStyle(
          fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w700,
          color: AppTheme.textMuted, letterSpacing: 1.2)),
        const SizedBox(height: 10),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Column(children: [
            _SettingsRow(Icons.eco_outlined,     'My Eco Impact',      onTap: () {}),
            _SettingsDivider(),
            _SettingsRow(Icons.credit_card,       'Payment Methods',    onTap: () {}),
            _SettingsDivider(),
            _SettingsRow(Icons.local_offer_outlined,'Promotions',       onTap: () {}),
            _SettingsDivider(),
            _SettingsRow(Icons.help_outline,      'Help Center',        onTap: () {}),
            _SettingsDivider(),
            _SettingsRow(Icons.settings_outlined, 'Settings',           onTap: () {}),
          ]),
        ),
        const SizedBox(height: 14),

        // Notifications toggle row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Row(children: [
            const Icon(Icons.notifications_outlined, size: 20, color: AppTheme.primary),
            const SizedBox(width: 12),
            const Expanded(child: Text('Push Notifications', style: TextStyle(
              fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500))),
            Switch(
              value: true, onChanged: (_) {},
              activeColor: AppTheme.primary,
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Logout ────────────────────────────────────────────────────
        OutlinedButton.icon(
          onPressed: () async {
            await auth.logout();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, '/login');
            }
          },
          icon: const Icon(Icons.logout, size: 16, color: AppTheme.danger),
          label: const Text('Log out', style: TextStyle(
            fontFamily: 'Inter', color: AppTheme.danger, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            side: const BorderSide(color: AppTheme.danger),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 80),
      ]),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(
      fontFamily: 'Inter', fontSize: 15,
      fontWeight: FontWeight.w800, color: AppTheme.primary)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(
      fontFamily: 'Inter', fontSize: 10, color: AppTheme.textMuted)),
  ]);
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 30, color: AppTheme.divider);
}

class _SettingsDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 48, endIndent: 0, color: AppTheme.divider);
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _SettingsRow(this.icon, this.label, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(
            fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500))),
          const Icon(Icons.chevron_right, size: 18, color: AppTheme.textMuted),
        ]),
      ),
    );
  }
}
