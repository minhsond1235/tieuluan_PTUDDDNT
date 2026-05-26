class PrescriptionItemModel {
  final String id;
  final String medicineName;
  final String dosage;
  final String frequency;
  final String duration;
  final String? instructions;
  final String? quantity;

  const PrescriptionItemModel({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
    this.quantity,
  });

  factory PrescriptionItemModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionItemModel(
      id: json['id']?.toString() ?? '',
      medicineName: json['medicineName']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      instructions: json['instructions']?.toString(),
      quantity: json['quantity']?.toString(),
    );
  }
}

class PrescriptionDoctorInfo {
  final String id;
  final String specialization;
  final String doctorName;
  final String? avatarUrl;

  const PrescriptionDoctorInfo({
    required this.id,
    required this.specialization,
    required this.doctorName,
    this.avatarUrl,
  });

  factory PrescriptionDoctorInfo.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;
    final name = user?['name']?.toString() ?? 'Bác sĩ';
    return PrescriptionDoctorInfo(
      id: json['id']?.toString() ?? '',
      specialization: json['specialization']?.toString() ?? '',
      doctorName: name,
      avatarUrl: user?['avatar']?.toString(),
    );
  }

  String get displayAvatarUrl {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) return avatarUrl!;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(doctorName)}&background=1B7EC2&color=fff';
  }
}

class PrescriptionModel {
  final String id;
  final String appointmentId;
  final String doctorId;
  final String patientId;
  final String? diagnosis;
  final String? notes;
  final String createdAt;
  final List<PrescriptionItemModel> items;
  final PrescriptionDoctorInfo? doctor;
  final String? appointmentDate;
  final String? appointmentTime;

  const PrescriptionModel({
    required this.id,
    required this.appointmentId,
    required this.doctorId,
    required this.patientId,
    this.diagnosis,
    this.notes,
    required this.createdAt,
    required this.items,
    this.doctor,
    this.appointmentDate,
    this.appointmentTime,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    final apptJson = json['appointment'] is Map
        ? Map<String, dynamic>.from(json['appointment'] as Map)
        : null;

    return PrescriptionModel(
      id: json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      diagnosis: json['diagnosis']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
      items: rawItems
          .map((e) => PrescriptionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      doctor: json['doctor'] != null
          ? PrescriptionDoctorInfo.fromJson(
              json['doctor'] as Map<String, dynamic>)
          : null,
      appointmentDate: _parseDateOnly(apptJson?['appointmentDate']?.toString()),
      appointmentTime: apptJson?['startTime']?.toString(),
    );
  }

  static String? _parseDateOnly(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.length == 10) return raw;
    return raw.substring(0, 10);
  }

  String get formattedDate {
    if (appointmentDate == null) return '';
    try {
      final parts = appointmentDate!.split('-');
      if (parts.length != 3) return appointmentDate!;
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    } catch (_) {
      return appointmentDate!;
    }
  }

  String get prescriptionCode =>
      'RX-${id.substring(0, 8).toUpperCase()}';
}
