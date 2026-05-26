class AppointmentDoctorInfo {
  final String id;
  final String specialization;
  final double consultationFee;
  final Map<String, dynamic>? user;

  AppointmentDoctorInfo({
    required this.id,
    required this.specialization,
    required this.consultationFee,
    this.user,
  });

  factory AppointmentDoctorInfo.fromJson(Map<String, dynamic> json) {
    return AppointmentDoctorInfo(
      id: json['id']?.toString() ?? '',
      specialization: json['specialization']?.toString() ?? '',
      consultationFee: (json['consultationFee'] ?? 0).toDouble(),
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
    );
  }

  String get doctorName => (user?['name'] as String?) ?? 'Bác sĩ';

  String get avatarUrl {
    final avatar = user?['avatar'] as String?;
    if (avatar != null && avatar.isNotEmpty) return avatar;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(doctorName)}&background=1B7EC2&color=fff';
  }
}

enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled;

  static AppointmentStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'CONFIRMED':
        return AppointmentStatus.confirmed;
      case 'IN_PROGRESS':
        return AppointmentStatus.inProgress;
      case 'COMPLETED':
        return AppointmentStatus.completed;
      case 'CANCELLED':
        return AppointmentStatus.cancelled;
      default:
        return AppointmentStatus.pending;
    }
  }

  String get displayName {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Chờ xác nhận';
      case AppointmentStatus.confirmed:
        return 'Đã xác nhận';
      case AppointmentStatus.inProgress:
        return 'Đang khám';
      case AppointmentStatus.completed:
        return 'Hoàn thành';
      case AppointmentStatus.cancelled:
        return 'Đã hủy';
    }
  }
}

class AppointmentModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String appointmentDate;
  final String startTime;
  final String endTime;
  final AppointmentStatus status;
  final String? notes;
  final AppointmentDoctorInfo? doctor;
  final String? createdAt;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.notes,
    this.doctor,
    this.createdAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      // appointmentDate is DateTime in Prisma → API returns ISO string; normalize to YYYY-MM-DD
      appointmentDate: _toDateOnly(json['appointmentDate']?.toString()),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      status: AppointmentStatus.fromString(json['status'] ?? 'PENDING'),
      notes: json['notes'],
      doctor: json['doctor'] != null
          ? AppointmentDoctorInfo.fromJson(
              json['doctor'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'],
    );
  }

  bool get canCancel =>
      status == AppointmentStatus.pending ||
      status == AppointmentStatus.confirmed;

  static String _toDateOnly(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    // Already YYYY-MM-DD
    if (raw.length == 10) return raw;
    // ISO datetime like "2026-05-20T00:00:00.000Z"
    return raw.substring(0, 10);
  }
}
