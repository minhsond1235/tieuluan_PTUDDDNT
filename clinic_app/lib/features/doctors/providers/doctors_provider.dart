import 'package:flutter/material.dart';
import '../data/doctors_repository.dart';
import '../data/models/doctor_model.dart';

enum DoctorsStatus { initial, loading, success, error }

class DoctorsProvider extends ChangeNotifier {
  final _repository = DoctorsRepository();

  // List state
  List<DoctorModel> _doctors = [];
  DoctorsStatus _listStatus = DoctorsStatus.initial;
  String? _listError;
  int _currentPage = 1;
  bool _hasMore = true;
  String? _selectedSpecialization;
  String _searchQuery = '';

  // Detail state
  DoctorModel? _selectedDoctor;
  DoctorsStatus _detailStatus = DoctorsStatus.initial;
  String? _detailError;

  // Slots state
  List<SlotModel> _slots = [];
  DoctorsStatus _slotsStatus = DoctorsStatus.initial;
  String? _slotsError;
  SlotModel? _selectedSlot;

  List<DoctorModel> get doctors {
    if (_searchQuery.isEmpty) return _doctors;
    return _doctors
        .where((d) =>
            d.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            d.specialization
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
        .toList();
  }

  DoctorsStatus get listStatus => _listStatus;
  String? get listError => _listError;
  bool get hasMore => _hasMore;
  String? get selectedSpecialization => _selectedSpecialization;
  String get searchQuery => _searchQuery;

  DoctorModel? get selectedDoctor => _selectedDoctor;
  DoctorsStatus get detailStatus => _detailStatus;
  String? get detailError => _detailError;

  List<SlotModel> get slots => _slots;
  DoctorsStatus get slotsStatus => _slotsStatus;
  String? get slotsError => _slotsError;
  SlotModel? get selectedSlot => _selectedSlot;

  Future<void> loadDoctors({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _doctors = [];
    }
    if (_listStatus == DoctorsStatus.loading) return;

    _listStatus = DoctorsStatus.loading;
    _listError = null;
    notifyListeners();

    try {
      final result = await _repository.getDoctors(
        page: _currentPage,
        limit: 10,
        specialization: _selectedSpecialization,
      );
      final newDoctors = result['doctors'] as List<DoctorModel>;
      final pagination = result['pagination'] as Map<String, dynamic>?;

      _doctors.addAll(newDoctors);
      _currentPage++;
      _hasMore = pagination != null &&
          _currentPage <= ((pagination['totalPages'] as int?) ?? 1);
      _listStatus = DoctorsStatus.success;
    } catch (e) {
      _listStatus = DoctorsStatus.error;
      _listError = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  void setSpecialization(String? specialization) {
    _selectedSpecialization = specialization;
    loadDoctors(refresh: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadDoctorDetail(String id) async {
    _detailStatus = DoctorsStatus.loading;
    _detailError = null;
    notifyListeners();

    try {
      _selectedDoctor = await _repository.getDoctorById(id);
      _detailStatus = DoctorsStatus.success;
    } catch (e) {
      _detailStatus = DoctorsStatus.error;
      _detailError = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> loadSlots(String doctorId, String date) async {
    _slotsStatus = DoctorsStatus.loading;
    _slotsError = null;
    _slots = [];
    _selectedSlot = null;
    notifyListeners();

    try {
      _slots = await _repository.getDoctorSlots(doctorId, date);
      _slotsStatus = DoctorsStatus.success;
    } catch (e) {
      _slotsStatus = DoctorsStatus.error;
      _slotsError = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  void selectSlot(SlotModel? slot) {
    _selectedSlot = slot;
    notifyListeners();
  }

  void resetSlots() {
    _slots = [];
    _selectedSlot = null;
    _slotsStatus = DoctorsStatus.initial;
    notifyListeners();
  }
}
