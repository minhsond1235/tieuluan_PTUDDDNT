import 'package:flutter/material.dart';
import '../data/appointments_repository.dart';
import '../data/models/appointment_model.dart';

enum AppointmentsStatus { initial, loading, success, error }

class AppointmentsProvider extends ChangeNotifier {
  final _repository = AppointmentsRepository();

  List<AppointmentModel> _appointments = [];
  AppointmentsStatus _status = AppointmentsStatus.initial;
  String? _errorMessage;
  bool _isBooking = false;
  String? _bookingError;

  List<AppointmentModel> get appointments => _appointments;
  AppointmentsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isBooking => _isBooking;
  String? get bookingError => _bookingError;

  List<AppointmentModel> get upcomingAppointments => _appointments
      .where((a) =>
          a.status == AppointmentStatus.pending ||
          a.status == AppointmentStatus.confirmed ||
          a.status == AppointmentStatus.inProgress)
      .toList();

  /// Danh sách bác sĩ đang có lịch hẹn chưa hoàn thành (không trùng id)
  Set<String> get activeDoctorIds => upcomingAppointments
      .map((a) => a.doctorId)
      .toSet();

  /// Cho phép đặt thêm lịch với [doctorId] nếu:
  /// - Bác sĩ đó đã có trong danh sách active (tái khám / đặt thêm slot), HOẶC
  /// - Số bác sĩ khác nhau đang active < 2
  bool canBookDoctor(String doctorId) {
    final ids = activeDoctorIds;
    return ids.contains(doctorId) || ids.length < 2;
  }

  /// Kiểm tra xem [date] + [startTime]–[endTime] có trùng với lịch hẹn active nào không.
  /// Format: date = "YYYY-MM-DD", time = "HH:mm"
  bool hasTimeConflict(String date, String startTime, String endTime) {
    final newStart = _parseTime(startTime);
    final newEnd = _parseTime(endTime);
    if (newStart == null || newEnd == null) return false;

    return upcomingAppointments.any((a) {
      if (a.appointmentDate != date) return false;
      final aStart = _parseTime(a.startTime);
      final aEnd = _parseTime(a.endTime);
      if (aStart == null || aEnd == null) return false;
      // Overlap: newStart < aEnd && newEnd > aStart
      return newStart < aEnd && newEnd > aStart;
    });
  }

  static int? _parseTime(String t) {
    final parts = t.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  List<AppointmentModel> get completedAppointments =>
      _appointments.where((a) => a.status == AppointmentStatus.completed).toList();

  List<AppointmentModel> get cancelledAppointments =>
      _appointments.where((a) => a.status == AppointmentStatus.cancelled).toList();

  Future<void> loadAppointments() async {
    _status = AppointmentsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _appointments = await _repository.getMyAppointments();
      _status = AppointmentsStatus.success;
    } catch (e) {
      _status = AppointmentsStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<AppointmentModel?> createAppointment({
    required String doctorId,
    required String appointmentDate,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    _isBooking = true;
    _bookingError = null;
    notifyListeners();

    try {
      final appointment = await _repository.createAppointment(
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        startTime: startTime,
        endTime: endTime,
        notes: notes,
      );
      _appointments.insert(0, appointment);
      _isBooking = false;
      notifyListeners();
      return appointment;
    } catch (e) {
      _isBooking = false;
      _bookingError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> cancelAppointment(String id, {String? cancelReason}) async {
    try {
      final updated = await _repository.cancelAppointment(id, cancelReason: cancelReason);
      final index = _appointments.indexWhere((a) => a.id == id);
      if (index != -1) {
        _appointments[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearBookingError() {
    _bookingError = null;
    notifyListeners();
  }
}
