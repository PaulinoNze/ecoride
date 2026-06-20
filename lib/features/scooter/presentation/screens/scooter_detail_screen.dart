import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../presentation/providers/scooter_provider.dart';
import '../../../rental/presentation/screens/checkout_screen.dart';

class ScooterDetailScreen extends StatelessWidget {
  const ScooterDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scooter = context.watch<ScooterProvider>().selected;
    if (scooter == null) {
      return const Scaffold(body: Center(child: Text('No scooter selected')));
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Stack(children: [
        // Grey map background hint
        Container(color: Colors.grey[300]),

        // Bottom sheet
        DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          builder: (context, ctrl) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(controller: ctrl, padding: EdgeInsets.zero, children: [
              // Handle
              Center(child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              )),

              // Scooter image area
              Stack(children: [
                Container(
                  height: 200, margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySurface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(child: Text('🛵', style: TextStyle(fontSize: 90))),
                ),
                Positioned(top: 28, left: 28,
                  child: StatusChip(status: scooter.status)),
              ]),

              Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + QR
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(scooter.model, style: const TextStyle(
                        fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700,
                        color: AppTheme.primary)),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.textMuted),
                        const SizedBox(width: 3),
                        Text(
                          '${scooter.distanceLabel}${scooter.lastLocation != null ? " • ${scooter.lastLocation}" : ""}',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ]),
                    ])),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.qr_code_2, size: 22, color: AppTheme.primary),
                    ),
                  ]),
                  const SizedBox(height: 16),

                  // Stats row
                  Row(children: [
                    _StatCard(label: 'Battery', value: '${scooter.batteryLevel}%',
                      icon: Icons.battery_std),
                    const SizedBox(width: 10),
                    _StatCard(label: 'Range', value: '${scooter.rangeKm.toStringAsFixed(0)}km',
                      icon: Icons.speed),
                    const SizedBox(width: 10),
                    _StatCard(label: 'Max Speed', value: '${scooter.maxSpeedKmh} km/h',
                      icon: Icons.flash_on),
                  ]),
                  const SizedBox(height: 16),

                  // Pricing
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySurface.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.primaryLight.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Standard Rate', style: TextStyle(
                          fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
                        Text('€${scooter.pricePerMinute.toStringAsFixed(2)} / min',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 18,
                            fontWeight: FontWeight.w800, color: AppTheme.primary)),
                      ]),
                      const Spacer(),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        const Text('Unlock Fee', style: TextStyle(
                          fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
                        Text('€${scooter.unlockFee.toStringAsFixed(2)}',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 18,
                            fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Quick estimate
                  _CostEstimator(scooter: scooter),
                  const SizedBox(height: 20),

                  // CTAs
                  PrimaryButton(
                    label: '⚡  Reserve (15 min)',
                    onTap: scooter.isAvailable ? () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const CheckoutScreen()));
                    } : null,
                  ),
                  const SizedBox(height: 10),
                  OutlineButton2(
                    label: '✈  Navigate to scooter',
                    icon: Icons.navigation_outlined,
                    onTap: () {},
                  ),
                  const SizedBox(height: 24),
                ],
              )),
            ]),
          ),
        ),

        // Back button
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
                ),
                child: const Icon(Icons.close, size: 18, color: AppTheme.textDark),
              ),
            ),
          ]),
        )),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.primarySurface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(
          fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primary)),
        Text(label, style: const TextStyle(
          fontFamily: 'Inter', fontSize: 10, color: AppTheme.textMuted)),
      ]),
    ));
  }
}

class _CostEstimator extends StatefulWidget {
  final dynamic scooter;
  const _CostEstimator({required this.scooter});
  @override State<_CostEstimator> createState() => _CostEstimatorState();
}

class _CostEstimatorState extends State<_CostEstimator> {
  int _mins = 15;

  @override
  Widget build(BuildContext context) {
    final cost = widget.scooter.estimateCost(_mins);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Estimated cost', style: TextStyle(
            fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),
          Text('€${cost.toStringAsFixed(2)}', style: const TextStyle(
            fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w800,
            color: AppTheme.primary)),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final m in [15, 30, 45, 60])
            GestureDetector(
              onTap: () => setState(() => _mins = m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 52, height: 32,
                decoration: BoxDecoration(
                  color: _mins == m ? AppTheme.primary : AppTheme.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Text('${m}m', style: TextStyle(
                  fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600,
                  color: _mins == m ? Colors.white : AppTheme.textDark))),
              ),
            ),
        ]),
      ]),
    );
  }
}
