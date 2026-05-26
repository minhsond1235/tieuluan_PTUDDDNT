import 'package:flutter/material.dart';
import '../../doctors/data/doctors_repository.dart';
import '../../doctors/data/models/doctor_model.dart';

enum HomeStatus { initial, loading, success, error }

class HomeProvider extends ChangeNotifier {
  final _repository = DoctorsRepository();

  List<DoctorModel> _doctors = [];
  HomeStatus _status = HomeStatus.initial;
  String? _error;
  String? _selectedSpecialization;

  List<DoctorModel> get doctors => _doctors;
  HomeStatus get status => _status;
  String? get error => _error;
  String? get selectedSpecialization => _selectedSpecialization;

  static const List<String> specializations = [
    'Tất cả',
    'Nội khoa',
    'Nhi khoa',
    'Tim mạch',
    'Thần kinh',
    'Da liễu',
    'Mắt',
    'Tai Mũi Họng',
    'Nha khoa',
    'Sản phụ khoa',
  ];

  Future<void> loadDoctors() async {
    _status = HomeStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getDoctors(
        page: 1,
        limit: 10,
        specialization: _selectedSpecialization,
      );
      _doctors = result['doctors'] as List<DoctorModel>;
      _status = HomeStatus.success;
    } catch (e) {
      _status = HomeStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  void setSpecialization(String? specialization) {
    _selectedSpecialization =
        (specialization == null || specialization == 'Tất cả')
            ? null
            : specialization;
    loadDoctors();
  }
}
