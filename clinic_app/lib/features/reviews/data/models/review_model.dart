class ReviewModel {
  final String id;
  final String appointmentId;
  final String doctorId;
  final String patientId;
  final int rating;
  final String? comment;
  final String createdAt;
  final String? patientName;
  final String? patientAvatar;

  ReviewModel({
    required this.id,
    required this.appointmentId,
    required this.doctorId,
    required this.patientId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.patientName,
    this.patientAvatar,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final patient = json['patient'] as Map<String, dynamic>?;
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'],
      createdAt: json['createdAt']?.toString() ?? '',
      patientName: patient?['name'] as String?,
      patientAvatar: patient?['avatar'] as String?,
    );
  }

  String get avatarUrl {
    if (patientAvatar != null && patientAvatar!.isNotEmpty) return patientAvatar!;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(patientName ?? 'U')}&background=1B7EC2&color=fff';
  }
}
