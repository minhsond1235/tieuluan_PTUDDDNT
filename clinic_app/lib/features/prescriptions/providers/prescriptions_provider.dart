import 'package:flutter/material.dart';
import '../data/prescriptions_repository.dart';
import '../data/models/prescription_model.dart';

enum PrescriptionsStatus { initial, loading, success, error }

class PrescriptionsProvider extends ChangeNotifier {
  final _repository = PrescriptionsRepository();

  List<PrescriptionModel> _prescriptions = [];
  PrescriptionsStatus _status = PrescriptionsStatus.initial;
  String? _error;
  bool _hasMore = true;
  int _currentPage = 1;

  List<PrescriptionModel> get prescriptions => _prescriptions;
  PrescriptionsStatus get status => _status;
  String? get error => _error;
  bool get hasMore => _hasMore;

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _prescriptions = [];
    }
    if (_status == PrescriptionsStatus.loading) return;

    _status = PrescriptionsStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getMyPrescriptions(
        page: _currentPage,
        limit: 10,
      );
      final newItems = result['prescriptions'] as List<PrescriptionModel>;
      final pagination = result['pagination'] as Map<String, dynamic>?;

      _prescriptions.addAll(newItems);
      _currentPage++;
      _hasMore = pagination != null &&
          _currentPage <= ((pagination['totalPages'] as int?) ?? 1);
      _status = PrescriptionsStatus.success;
    } catch (e) {
      _status = PrescriptionsStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<PrescriptionModel?> getByAppointment(String appointmentId) async {
    try {
      return await _repository.getPrescriptionByAppointment(appointmentId);
    } catch (_) {
      return null;
    }
  }

  Future<PrescriptionModel?> getById(String id) async {
    try {
      return await _repository.getPrescriptionById(id);
    } catch (_) {
      return null;
    }
  }

  void reset() {
    _prescriptions = [];
    _status = PrescriptionsStatus.initial;
    _error = null;
    _hasMore = true;
    _currentPage = 1;
    notifyListeners();
  }
}
