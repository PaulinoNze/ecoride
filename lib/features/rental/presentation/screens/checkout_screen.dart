import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../scooter/presentation/providers/scooter_provider.dart';
import '../../presentation/providers/rental_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _duration    = 45;
  int _payIdx      = 0;
  final _durations = [15, 30, 45, 60];

  final _methods = [
    {'label': 'Apple Pay', 'sub': 'Default method', 'icon': '💳'},
    {'label': '•••• 8829', 'sub': 'Visa Carbon', 'icon': '💳'},
  ];

  double get _baseFare => 2.00;
  double get _durationCost => _duration * 0.25;
  double get _ecoIncentive => 1.50;
  double get _total => (_baseFare + _durationCost - _ecoIncentive).clamp(0, double.infinity);

  Future<void> _confirm() async {
    final scooter = context.read<ScooterProvider>().selected;
    if (scooter == null) return;

    final rp = context.read<RentalProvider>();
    final ok = await rp.createRental(
      scooterId: scooter.id,
      durationMinutes: _duration,
      paymentMethod: _methods[_payIdx]['label']!,
    );

    if (!mounted) return;
    if (ok) {
      _showSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(rp.error ?? 'Payment failed'),
          backgroundColor: AppTheme.danger));
    }
  }

  void _showSuccess() {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎉', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 14),
          const Text('Ride Confirmed!', style: TextStyle(
            fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w800,
            color: AppTheme.primary)),
          const SizedBox(height: 8),
          Text('Your scooter is reserved for $_duration minutes.\nHead over and scan the QR code to unlock.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppTheme.textMuted, height: 1.5)),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Track My Ride',
            onTap: () {
              Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scooter = context.watch<ScooterProvider>().selected;
    final rp      = context.watch<RentalProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: const BackButton(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Step 2 of 2: Payment',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600, color: AppTheme.primary)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 1.0, minHeight: 4,
                  backgroundColor: AppTheme.primarySurface,
                  valueColor: AlwaysStoppedAnimation(AppTheme.primary),
                ),
              ),
            ]),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Scooter summary card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('🛵', style: TextStyle(fontSize: 30))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(scooter?.model ?? 'Scooter', style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700)),
                Row(children: [
                  const Icon(Icons.flash_on, size: 13, color: AppTheme.primary),
                  Text(' ${scooter?.batteryLevel ?? 0}% Battery',
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted)),
                ]),
                Text('ID: ${scooter?.assetId ?? '—'}',
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted)),
              ])),
              Opacity(opacity: 0.1,
                child: Text('🍃', style: TextStyle(fontSize: 40))),
            ]),
          ),
          const SizedBox(height: 14),

          // Duration selector
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Rental Duration', style: TextStyle(
                fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                GestureDetector(
                  onTap: () => setState(() { if (_duration > 15) _duration -= 15; }),
                  child: const Icon(Icons.remove_circle_outline, color: AppTheme.primary)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('$_duration min', style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w700))),
                GestureDetector(
                  onTap: () => setState(() { if (_duration < 60) _duration += 15; }),
                  child: const Icon(Icons.add_circle_outline, color: AppTheme.primary)),
              ]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children:
                _durations.map((m) => GestureDetector(
                  onTap: () => setState(() => _duration = m),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 58, height: 34,
                    decoration: BoxDecoration(
                      color: _duration == m ? AppTheme.primary : AppTheme.primarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('$m', style: TextStyle(
                      fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
                      color: _duration == m ? Colors.white : AppTheme.textDark))),
                  ),
                )).toList()),
            ]),
          ),
          const SizedBox(height: 14),

          // Price breakdown
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(children: [
              _PriceLine('Base Fare', '\$${_baseFare.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _PriceLine('Duration ($_duration min)', '\$${_durationCost.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _PriceLine('Eco-Incentive', '-\$${_ecoIncentive.toStringAsFixed(2)}',
                valueColor: AppTheme.primary),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total Price', style: TextStyle(
                  fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700)),
                Text('\$${_total.toStringAsFixed(2)}', style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.w800,
                  color: AppTheme.primary)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),

          // Payment methods
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Payment Method', style: TextStyle(
              fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700)),
            const Text('Add New', style: TextStyle(
              fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
              color: AppTheme.primary)),
          ]),
          const SizedBox(height: 10),
          ..._methods.asMap().entries.map((e) => GestureDetector(
            onTap: () => setState(() => _payIdx = e.key),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _payIdx == e.key ? AppTheme.primary : AppTheme.divider,
                  width: _payIdx == e.key ? 1.5 : 1,
                ),
              ),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(child: Icon(Icons.credit_card, size: 18, color: AppTheme.primary)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.value['label']!, style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(e.value['sub']!, style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
                ])),
                Radio<int>(
                  value: e.key, groupValue: _payIdx,
                  onChanged: (v) => setState(() => _payIdx = v!),
                  activeColor: AppTheme.primary,
                ),
              ]),
            ),
          )),

          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.lock_outline, size: 13, color: AppTheme.textMuted),
            const SizedBox(width: 5),
            Text('Secured payment via EcoSafe™',
              style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: Colors.grey[400])),
          ]),
          const SizedBox(height: 16),

          PrimaryButton(
            label: 'Confirm & Pay \$${_total.toStringAsFixed(2)}  →',
            onTap: _confirm,
            loading: rp.loading,
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  const _PriceLine(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppTheme.textMuted)),
      Text(value, style: TextStyle(
        fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600,
        color: valueColor ?? AppTheme.textDark)),
    ]);
  }
}
