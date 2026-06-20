import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../scooter/presentation/providers/scooter_provider.dart';
import '../../../scooter/data/models/scooter_model.dart';
import '../../../rental/presentation/providers/rental_provider.dart';
import '../../../rental/data/models/rental_model.dart';
import '../../../scooter/presentation/screens/scooter_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final sp   = context.watch<ScooterProvider>();
    final rp   = context.watch<RentalProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(child: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          await sp.loadAll();
          await rp.loadHistory();
        },
        child: CustomScrollView(slivers: [
          // AppBar
          SliverAppBar(
            backgroundColor: Colors.white,
            floating: true, snap: true, elevation: 0,
            title: Row(children: [
              const EcoLogo(size: 28, color: AppTheme.primary),
              const SizedBox(width: 8),
              const Text('EcoRide', style: TextStyle(
                fontFamily: 'Inter', fontSize: 18,
                fontWeight: FontWeight.w800, color: AppTheme.primary)),
            ]),
            actions: [
              if (user != null)
                Padding(padding: const EdgeInsets.only(right: 16),
                  child: CircleAvatar(
                    radius: 17, backgroundColor: AppTheme.primary,
                    child: Text(user.initials, style: const TextStyle(
                      fontFamily: 'Inter', fontSize: 12,
                      fontWeight: FontWeight.w700, color: Colors.white)),
                  )),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Active rental banner
              if (rp.hasActive) ...[
                _ActiveRentalBanner(rental: rp.active!),
                const SizedBox(height: 14),
              ],

              // Hero
              Container(
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryMedium],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(18),
                child: Stack(children: [
                  Positioned(right: -10, bottom: -20,
                    child: Text('🛴', style: TextStyle(
                      fontSize: 90, color: Colors.white.withOpacity(0.15)))),
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('Ready for a green ride?', style: TextStyle(
                      fontFamily: 'Inter', fontSize: 17,
                      fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('Find the nearest scooter and save CO₂ today.',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                        color: Colors.white.withOpacity(0.85))),
                  ]),
                ]),
              ),
              const SizedBox(height: 14),

              // Search
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Row(children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, size: 18, color: Colors.grey[400]),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Search for a destination',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: Colors.grey[400]))),
                  Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary, borderRadius: BorderRadius.circular(8)),
                    child: const Text('Find', style: TextStyle(
                      fontFamily: 'Inter', fontSize: 12,
                      fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ]),
              ),
              const SizedBox(height: 16),

              // Eco impact
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.eco_outlined, color: Colors.white.withOpacity(0.7), size: 13),
                    const SizedBox(width: 5),
                    Text('YOUR ECO IMPACT', style: TextStyle(
                      fontFamily: 'Inter', fontSize: 10, fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.7), letterSpacing: 1)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${(user?.co2Saved ?? 0).toStringAsFixed(1)} kg',
                        style: const TextStyle(fontFamily: 'Inter', fontSize: 26,
                          fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('CO₂ Saved This Week', style: TextStyle(
                        fontFamily: 'Inter', fontSize: 11,
                        color: Colors.white.withOpacity(0.75))),
                    ])),
                    Container(width: 1, height: 40, color: Colors.white24),
                    Expanded(child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${(user?.greenKm ?? 0).toStringAsFixed(0)} km',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 26,
                            fontWeight: FontWeight.w800, color: Colors.white)),
                        Text('Total Distance', style: TextStyle(
                          fontFamily: 'Inter', fontSize: 11,
                          color: Colors.white.withOpacity(0.75))),
                      ]),
                    )),
                  ]),
                  const SizedBox(height: 10),
                  Text('Top 5% in your city 🏆', style: TextStyle(
                    fontFamily: 'Inter', fontSize: 11,
                    color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w500)),
                ]),
              ),
              const SizedBox(height: 20),

              // Nearby
              SectionHeader(title: 'Nearby Scooters', action: 'View Map', onAction: () {}),
              const SizedBox(height: 12),

              if (sp.loading)
                const Center(child: CircularProgressIndicator(color: AppTheme.primary))
              else if (sp.all.isEmpty)
                Center(child: Column(children: [
                  const Text('🛴', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  Text('No scooters nearby', style: TextStyle(
                    fontFamily: 'Inter', color: Colors.grey[500], fontSize: 14)),
                ]))
              else
                SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: sp.all.take(6).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (ctx, i) {
                      final s = sp.all[i];
                      return _ScooterCard(scooter: s, onTap: () {
                        sp.select(s);
                        Navigator.push(ctx, MaterialPageRoute(
                          builder: (_) => const ScooterDetailScreen()));
                      });
                    },
                  ),
                ),

              const SizedBox(height: 20),

              // Action banners
              Row(children: [
                Expanded(child: _ActionBanner(emoji: '🎁', title: 'Refer a friend',
                  sub: 'Get \$10 for every new rider.', color: AppTheme.primary)),
                const SizedBox(width: 10),
                Expanded(child: _ActionBanner(emoji: '🌲', title: 'Eco Impact',
                  sub: 'See your full forest growth.', color: AppTheme.primaryDark)),
              ]),

              const SizedBox(height: 20),

              // Recent rides
              if (rp.rentals.isNotEmpty) ...[
                const SectionHeader(title: 'Recent Rides'),
                const SizedBox(height: 10),
                ...rp.rentals.take(3).map((r) => _RecentRideRow(rental: r)),
              ],

              const SizedBox(height: 80),
            ])),
          ),
        ]),
      )),
    );
  }
}

class _ActiveRentalBanner extends StatelessWidget {
  final RentalModel rental;
  const _ActiveRentalBanner({required this.rental});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primarySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryLight.withOpacity(0.5)),
      ),
      child: Row(children: [
        const Text('🛴', style: TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Ride in progress', style: TextStyle(
            fontFamily: 'Inter', fontSize: 13,
            fontWeight: FontWeight.w700, color: AppTheme.primary)),
          Text('${rental.scooterModel} • ${rental.durationMinutes} min reserved',
            style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.danger, borderRadius: BorderRadius.circular(8)),
          child: const Text('End Ride', style: TextStyle(
            fontFamily: 'Inter', fontSize: 12,
            fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      ]),
    );
  }
}

class _ScooterCard extends StatelessWidget {
  final ScooterModel scooter;
  final VoidCallback onTap;
  const _ScooterCard({required this.scooter, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 152,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 60, width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(child: Text('🛵', style: TextStyle(fontSize: 32))),
          ),
          const SizedBox(height: 8),
          if (scooter.status == 'AVAILABLE')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(6)),
              child: const Text('PRO', style: TextStyle(
                fontFamily: 'Inter', fontSize: 9,
                fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          const SizedBox(height: 3),
          Text(scooter.assetId, style: const TextStyle(
            fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w700)),
          Row(children: [
            const Icon(Icons.battery_std, size: 11, color: AppTheme.primary),
            const SizedBox(width: 2),
            Text('${scooter.batteryLevel}%', style: const TextStyle(
              fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
          ]),
        ]),
      ),
    );
  }
}

class _ActionBanner extends StatelessWidget {
  final String emoji, title, sub;
  final Color color;
  const _ActionBanner({required this.emoji, required this.title, required this.sub, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(
        fontFamily: 'Inter', fontSize: 13,
        fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 3),
      Text(sub, style: TextStyle(
        fontFamily: 'Inter', fontSize: 11,
        color: Colors.white.withOpacity(0.8))),
    ]),
  );
}

class _RecentRideRow extends StatelessWidget {
  final RentalModel rental;
  const _RecentRideRow({required this.rental});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.divider),
    ),
    child: Row(children: [
      const Text('🛴', style: TextStyle(fontSize: 22)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(rental.displayName, style: const TextStyle(
          fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600)),
        Text('${rental.durationMinutes} min',
          style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
      ])),
      StatusChip(status: rental.status),
      const SizedBox(width: 8),
      Text('-${((rental.distanceKm ?? 0) * 0.12).toStringAsFixed(1)}kg CO₂',
        style: const TextStyle(fontFamily: 'Inter', fontSize: 11,
          color: AppTheme.primary, fontWeight: FontWeight.w600)),
    ]),
  );
}
