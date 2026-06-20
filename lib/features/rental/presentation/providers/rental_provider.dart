import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../data/models/rental_model.dart';
import '../../../../core/network/api_client.dart';

class RentalProvider extends ChangeNotifier {
  List<RentalModel> _rentals = [];
  RentalModel?      _active;
  bool   _loading = false;
  String? _error;

  List<RentalModel> get rentals  => _rentals;
  RentalModel?      get active   => _active;
  bool              get loading  => _loading;
  String?           get error    => _error;
  bool get hasActive => _active != null;

  Future<bool> createRental({
    required int scooterId,
    required int durationMinutes,
    required String paymentMethod,
    double? lat,
    double? lng,
  }) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.post('/rentals', data: {
        'scooterId': scooterId,
        'durationMinutes': durationMinutes,
        'paymentMethod': paymentMethod,
        if (lat != null) 'startLatitude': lat,
        if (lng != null) 'startLongitude': lng,
      });
      _active = RentalModel.fromJson(res.data['data']);
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Could not start rental';
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<bool> endRental(int rentalId) async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.post('/rentals/$rentalId/end');
      final ended = RentalModel.fromJson(res.data['data']);
      _active = null;
      _rentals.insert(0, ended);
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Could not end rental';
      return false;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> loadHistory() async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.get('/rentals/my');
      _rentals = (res.data['data'] as List)
          .map((j) => RentalModel.fromJson(j)).toList();
      _active  = _rentals.cast<RentalModel?>()
          .firstWhere((r) => r?.isInProgress ?? false, orElse: () => null);
    } catch (_) {} finally {
      _loading = false; notifyListeners();
    }
  }

  double get totalCo2 => _rentals
      .where((r) => r.isCompleted)
      .fold(0, (s, r) => s + (r.distanceKm ?? 0) * 0.12);

  double get totalKm => _rentals
      .where((r) => r.isCompleted)
      .fold(0, (s, r) => s + (r.distanceKm ?? 0));

  double get totalSpent => _rentals
      .where((r) => r.isCompleted)
      .fold(0, (s, r) => s + r.totalCost);
}
