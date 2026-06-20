import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../data/models/scooter_model.dart';
import '../../../../core/network/api_client.dart';

class ScooterProvider extends ChangeNotifier {
  List<ScooterModel> _nearby  = [];
  List<ScooterModel> _all     = [];
  ScooterModel?      _selected;
  bool  _loading = false;
  String? _error;

  List<ScooterModel> get nearby   => _nearby;
  List<ScooterModel> get all      => _all;
  ScooterModel?      get selected => _selected;
  bool               get loading  => _loading;
  String?            get error    => _error;

  Future<void> loadNearby(double lat, double lng) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiClient.instance.dio.get('/scooters/nearby',
          queryParameters: {'lat': lat, 'lng': lng, 'radius': 2.0, 'limit': 20});
      final list = (res.data['data'] as List)
          .map((j) => ScooterModel.fromJson(j)).toList();
      _nearby = list;
      // Merge into _all for the map
      for (final s in list) {
        if (!_all.any((e) => e.id == s.id)) _all.add(s);
      }
    } on DioException catch (e) {
      _error = e.message;
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> loadAll() async {
    try {
      final res = await ApiClient.instance.dio.get('/scooters');
      _all = (res.data['data'] as List)
          .map((j) => ScooterModel.fromJson(j)).toList();
      notifyListeners();
    } catch (_) {}
  }

  void select(ScooterModel? s) {
    _selected = s;
    notifyListeners();
  }

  ScooterModel? findById(int id) =>
      _all.cast<ScooterModel?>().firstWhere((s) => s?.id == id, orElse: () => null);
}
