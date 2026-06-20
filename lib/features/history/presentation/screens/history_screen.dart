import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../rental/presentation/providers/rental_provider.dart';
import '../../../rental/data/models/rental_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<RentalProvider>();
    final now = DateTime.now();
    final monthName = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'][now.month - 1];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('EcoRide'),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16, backgroundColor: AppTheme.primarySurface,
              backgroundImage: null,
              child: const Icon(Icons.person, size: 18, color: AppTheme.primary),
            )),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () => rp.loadHistory(),
        child: rp.loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(delegate: SliverChildListDelegate([

                  // Monthly summary card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryLight.withOpacity(0.3)),
                    ),
                    child: Stack(children: [
                      Positioned(right: -8, top: -8,
                        child: Opacity(opacity: 0.07,
                          child: Text('🍃', style: TextStyle(fontSize: 70)))),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('$monthName Summary',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 16,
                            fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                        const SizedBox(height: 4),
                        Text("Great job! You've saved ${rp.totalCo2.toStringAsFixed(1)}kg of CO₂ this month.",
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 12,
                            color: AppTheme.textMuted)),
                        const SizedBox(height: 14),
                        Row(children: [
                          _SumStat('Total Trips', '${rp.rentals.length}'),
                          const SizedBox(width: 20),
                          _SumStat('Distance', '${rp.totalKm.toStringAsFixed(1)}km'),
                          const SizedBox(width: 20),
                          _SumStat('Spent', '\$${rp.totalSpent.toStringAsFixed(0)}'),
                        ]),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Section header
                  const Text('RECENT RIDES', style: TextStyle(
                    fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted, letterSpacing: 1)),
                  const SizedBox(height: 12),

                  if (rp.rentals.isEmpty) ...[
                    const SizedBox(height: 60),
                    Center(child: Column(children: [
                      const Text('🛴', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      const Text('No trips yet — go explore!',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                          fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                    ])),
                  ] else
                    ...rp.rentals.map((r) => _RideCard(rental: r)),

                  const SizedBox(height: 16),

                  // Action banners
                  Row(children: [
                    Expanded(child: _BannerBtn(
                      emoji: '🎁',
                      title: 'Refer a friend',
                      sub: 'Get \$10 for every new rider.',
                      color: AppTheme.primary,
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: _BannerBtn(
                      emoji: '🌲',
                      title: 'Eco Impact',
                      sub: 'See your full forest growth.',
                      color: AppTheme.primaryDark,
                    )),
                  ]),
                  const SizedBox(height: 80),
                ])),
              ),
            ]),
      ),
    );
  }
}

class _SumStat extends StatelessWidget {
  final String label, value;
  const _SumStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
    Text(value, style: const TextStyle(
      fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.primary)),
  ]);
}

class _RideCard extends StatelessWidget {
  final RentalModel rental;
  const _RideCard({required this.rental});

  @override
  Widget build(BuildContext context) {
    final started = DateTime.tryParse(rental.startedAt) ?? DateTime.now();
    final isToday = DateTime.now().difference(started).inDays == 0;
    final dateStr = isToday
        ? 'Today, ${started.hour.toString().padLeft(2,'0')}:${started.minute.toString().padLeft(2,'0')} ${started.hour >= 12 ? "PM" : "AM"}'
        : '${["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"][started.month-1]} ${started.day}, ${started.hour.toString().padLeft(2,'0')}:${started.minute.toString().padLeft(2,'0')} ${started.hour >= 12 ? "PM" : "AM"}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(children: [
        // Thumbnail
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: AppTheme.primarySurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('🛵', style: TextStyle(fontSize: 28))),
        ),
        const SizedBox(width: 12),

        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(rental.displayName, style: const TextStyle(
              fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700))),
            StatusChip(status: rental.status),
          ]),
          const SizedBox(height: 4),
          Text(dateStr, style: const TextStyle(
            fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.access_time, size: 12, color: AppTheme.textMuted),
            const SizedBox(width: 3),
            Text('${rental.durationMinutes}m',
              style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
            const SizedBox(width: 10),
            const Icon(Icons.navigation_outlined, size: 12, color: AppTheme.textMuted),
            const SizedBox(width: 3),
            Text('${(rental.distanceKm ?? 0).toStringAsFixed(1)}km',
              style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
            const SizedBox(width: 10),
            const Icon(Icons.credit_card, size: 12, color: AppTheme.textMuted),
            const SizedBox(width: 3),
            Text('\$${rental.totalCost.toStringAsFixed(2)}',
              style: const TextStyle(fontFamily: 'Inter', fontSize: 11,
                fontWeight: FontWeight.w600, color: AppTheme.textDark)),
          ]),
        ])),
      ]),
    );
  }
}

class _BannerBtn extends StatelessWidget {
  final String emoji, title, sub;
  final Color color;
  const _BannerBtn({required this.emoji, required this.title, required this.sub, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontFamily: 'Inter', fontSize: 13,
        fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 3),
      Text(sub, style: TextStyle(fontFamily: 'Inter', fontSize: 11,
        color: Colors.white.withOpacity(0.8))),
    ]),
  );
}
