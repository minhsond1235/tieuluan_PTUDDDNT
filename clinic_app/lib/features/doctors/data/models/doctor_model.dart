class WorkingScheduleModel {
  final int dayOfWeek; // 0=Sun,1=Mon,2=Tue,3=Wed,4=Thu,5=Fri,6=Sat
  final String startTime;
  final String endTime;
  final int slotDuration;

  const WorkingScheduleModel({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
  });

  factory WorkingScheduleModel.fromJson(Map<String, dynamic> json) {
    return WorkingScheduleModel(
      dayOfWeek: json['dayOfWeek'] as int? ?? 0,
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      slotDuration: json['slotDuration'] as int? ?? 30,
    );
  }
}

class DoctorUserInfo {
  final String name;
  final String? avatar;

  DoctorUserInfo({required this.name, this.avatar});

  factory DoctorUserInfo.fromJson(Map<String, dynamic> json) {
    return DoctorUserInfo(
      name: json['name'] ?? '',
      avatar: json['avatar'],
    );
  }

  String get avatarUrl {
    if (avatar != null && avatar!.isNotEmpty) return avatar!;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=1B7EC2&color=fff';
  }
}

class DoctorModel {
  final String id;
  final String userId;
  final String specialization;
  final String? bio;
  final int experienceYears;
  final double consultationFee;
  final String? clinicAddress;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final DoctorUserInfo user;
  final List<WorkingScheduleModel> workingSchedules;

  DoctorModel({
    required this.id,
    required this.userId,
    required this.specialization,
    this.bio,
    required this.experienceYears,
    required this.consultationFee,
    this.clinicAddress,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.user,
    this.workingSchedules = const [],
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    final rawSchedules = json['workingSchedules'] as List<dynamic>? ?? [];
    return DoctorModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      specialization: json['specialization'] ?? '',
      bio: json['bio'],
      experienceYears: json['experienceYears'] ?? 0,
      consultationFee: (json['consultationFee'] ?? 0).toDouble(),
      clinicAddress: json['clinicAddress'],
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      isAvailable: json['isAvailable'] ?? true,
      user: DoctorUserInfo.fromJson(json['user'] ?? {}),
      workingSchedules: rawSchedules
          .map((e) =>
              WorkingScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Set<int> get workingDays =>
      workingSchedules.map((s) => s.dayOfWeek).toSet();

  String get avatarUrl => user.avatarUrl;
  String get name => user.name;

  String get bannerUrl =>
      'https://picsum.photos/seed/$id/400/200';
}

class SlotModel {
  final String startTime;
  final String endTime;
  final bool isAvailable;

  SlotModel({
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      isAvailable: json['isAvailable'] ?? false,
    );
  }

  String get displayTime {
    return '${_fmt(startTime)} - ${_fmt(endTime)}';
  }

  String _fmt(String t) {
    final parts = t.split(':');
    if (parts.length >= 2) return '${parts[0]}:${parts[1]}';
    return t;
  }
}
