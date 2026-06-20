import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../scooter/presentation/providers/scooter_provider.dart';
import '../../../scooter/data/models/scooter_model.dart';
import '../../../scooter/presentation/screens/scooter_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapCtrl = MapController();
  String _activeFilter = 'Available';
  final _filters = ['Available', 'Nearby', 'Cheap'];
  ScooterModel? _bottomScooter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScooterProvider>().loadNearby(
        AppConstants.defaultLat,
        AppConstants.defaultLng,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ScooterProvider>();
    final scooters = sp.all.where((s) => s.latitude != null && s.longitude != null).toList();

    return Scaffold(
      body: Stack(children: [
        // ── Map ─────────────────────────────────────────────────────────
        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: const LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
            initialZoom: AppConstants.defaultZoom,
            onTap: (_, __) => setState(() => _bottomScooter = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ma.fsbm.ecoride',
            ),
            MarkerLayer(markers: scooters.map((s) {
              final isSelected = _bottomScooter?.id == s.id;
              return Marker(
                point: LatLng(s.latitude!, s.longitude!),
                width: 44, height: 44,
                child: GestureDetector(
                  onTap: () => setState(() => _bottomScooter = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 44 : 36,
                    height: isSelected ? 44 : 36,
                    decoration: BoxDecoration(
                      color: _statusColor(s.status),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [BoxShadow(
                        color: _statusColor(s.status).withOpacity(0.4),
                        blurRadius: 8, spreadRadius: 1,
                      )],
                    ),
                    child: const Center(child: Text('🛴', style: TextStyle(fontSize: 16))),
                  ),
                ),
              );
            }).toList()),
          ],
        ),

        // ── Safe-area overlay ────────────────────────────────────────────
        SafeArea(child: Column(children: [
          // Search bar
          Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1),
                  blurRadius: 10, offset: const Offset(0, 2))],
              ),
              child: Row(children: [
                const SizedBox(width: 12),
                const Icon(Icons.search, color: AppTheme.textMuted, size: 18),
                const SizedBox(width: 8),
                const Expanded(child: Text('Find a scooter near you',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppTheme.textMuted))),
                Container(
                  margin: const EdgeInsets.all(5),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.tune, size: 16, color: AppTheme.primary),
                ),
              ]),
            )),

          // Filter chips
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(children: _filters.map((f) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _activeFilter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _activeFilter == f ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
                      blurRadius: 6, offset: const Offset(0, 1))],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      f == 'Available' ? Icons.check_circle_outline
                        : f == 'Nearby' ? Icons.near_me_outlined
                        : Icons.payments_outlined,
                      size: 14,
                      color: _activeFilter == f ? Colors.white : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(f, style: TextStyle(
                      fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600,
                      color: _activeFilter == f ? Colors.white : AppTheme.textDark,
                    )),
                  ]),
                ),
              ),
            )).toList()),
          ),
        ])),

        // ── Locate FAB ───────────────────────────────────────────────────
        Positioned(right: 16, bottom: _bottomScooter != null ? 280 : 100,
          child: FloatingActionButton.small(
            backgroundColor: Colors.white,
            elevation: 3,
            onPressed: () => _mapCtrl.move(
              const LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
              AppConstants.defaultZoom,
            ),
            child: const Icon(Icons.my_location, color: AppTheme.primary),
          )),

        // ── Bottom drawer: nearby list ────────────────────────────────────
        Positioned(bottom: 0, left: 0, right: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            height: _bottomScooter != null ? 300 : 180,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, -4))],
            ),
            child: Column(children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),

              if (_bottomScooter != null) ...[
                // Selected scooter mini card
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () {
                      context.read<ScooterProvider>().select(_bottomScooter);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const ScooterDetailScreen()));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primaryLight.withOpacity(0.4)),
                      ),
                      child: Row(children: [
                        const Text('🛵', style: TextStyle(fontSize: 32)),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_bottomScooter!.model, style: const TextStyle(
                            fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w700)),
                          Text(_bottomScooter!.lastLocation ?? 'Unknown location',
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppTheme.textMuted)),
                          const SizedBox(height: 4),
                          BatteryBar(level: _bottomScooter!.batteryLevel),
                        ])),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('€${_bottomScooter!.pricePerMinute.toStringAsFixed(2)}/min',
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 14,
                              fontWeight: FontWeight.w700, color: AppTheme.primary)),
                          const SizedBox(height: 4),
                          StatusChip(status: _bottomScooter!.status),
                        ]),
                      ]),
                    ),
                  )),
                const Divider(height: 20, indent: 16, endIndent: 16),
              ],

              // Nearby list header
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(title: 'Nearby scooters', action: 'See all', onAction: () {})),
              const SizedBox(height: 8),

              // Scooter list
              Expanded(child: sp.loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: scooters.length.clamp(0, 5),
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final s = scooters[i];
                      return GestureDetector(
                        onTap: () {
                          setState(() => _bottomScooter = s);
                          _mapCtrl.move(LatLng(s.latitude!, s.longitude!), 16);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: AppTheme.primarySurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(child: Text('🛴', style: TextStyle(fontSize: 18))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(s.assetId, style: const TextStyle(
                                fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600)),
                              Text('${s.batteryLevel}% • ${s.lastLocation ?? ''}',
                                style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppTheme.textMuted)),
                            ])),
                            Text('€${s.pricePerMinute.toStringAsFixed(2)}/min',
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 13,
                                fontWeight: FontWeight.w600, color: AppTheme.primary)),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right, size: 18, color: AppTheme.textMuted),
                          ]),
                        ),
                      );
                    },
                  )),
            ]),
          )),
      ]),
    );
  }

  Color _statusColor(String status) => switch (status) {
    'AVAILABLE'   => AppTheme.primary,
    'LOW_BATTERY' => AppTheme.amber,
    'MAINTENANCE' => Colors.grey,
    'IN_USE'      => Colors.blue,
    _             => AppTheme.danger,
  };
}
