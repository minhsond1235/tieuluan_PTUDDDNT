import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String? appointmentId;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    this.appointmentId,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString(),
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isRead: json['isRead'] as bool? ?? false,
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        userId: userId,
        appointmentId: appointmentId,
        type: type,
        title: title,
        message: message,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  IconData get icon {
    switch (type) {
      case 'APPOINTMENT_CONFIRMED':
        return Icons.check_circle_rounded;
      case 'APPOINTMENT_COMPLETED':
        return Icons.task_alt_rounded;
      case 'APPOINTMENT_CANCELLED':
        return Icons.cancel_rounded;
      case 'APPOINTMENT_REMINDER':
        return Icons.notifications_active_rounded;
      case 'PRESCRIPTION_CREATED':
        return Icons.medication_rounded;
      default:
        return Icons.local_hospital_rounded;
    }
  }

  Color get iconColor {
    switch (type) {
      case 'APPOINTMENT_CONFIRMED':
        return AppColors.statusConfirmed;
      case 'APPOINTMENT_COMPLETED':
        return AppColors.statusCompleted;
      case 'APPOINTMENT_CANCELLED':
        return AppColors.statusCancelled;
      case 'APPOINTMENT_REMINDER':
        return AppColors.statusPending;
      case 'PRESCRIPTION_CREATED':
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }

  String get timeAgo {
    try {
      final dt = DateTime.parse(createdAt).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'Vừa xong';
      if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
      if (diff.inHours < 24) return '${diff.inHours} giờ trước';
      if (diff.inDays < 7) return '${diff.inDays} ngày trước';
      return '${(diff.inDays / 7).floor()} tuần trước';
    } catch (_) {
      return '';
    }
  }
}
