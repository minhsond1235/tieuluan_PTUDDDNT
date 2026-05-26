import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    } catch (_) {}
    return 'http://localhost:3000';
  }

  static const String register = '/api/auth/register';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendOtp = '/api/auth/resend-otp';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';

  static const String doctors = '/api/doctors';
  static String doctorById(String id) => '/api/doctors/$id';
  static String doctorSlots(String id) => '/api/doctors/$id/slots';

  static const String appointments = '/api/appointments';
  static const String myAppointments = '/api/appointments/my';
  static String cancelAppointment(String id) => '/api/appointments/$id/cancel';

  static const String notifications = '/api/notifications';
  static const String notificationsUnreadCount = '/api/notifications/unread-count';
  static const String notificationsReadAll = '/api/notifications/read-all';
  static String notificationMarkRead(String id) => '/api/notifications/$id/read';

  static const String profile = '/api/profile';
  static const String changePassword = '/api/profile/change-password';

  static const String reviews = '/api/reviews';
  static String reviewsByDoctor(String doctorId) => '/api/reviews/doctor/$doctorId';
  static String reviewByAppointment(String id) => '/api/reviews/appointment/$id';

  static const String prescriptions = '/api/prescriptions';
  static const String myPrescriptions = '/api/prescriptions/my';
  static String prescriptionByAppointment(String id) =>
      '/api/prescriptions/appointment/$id';
  static String prescriptionById(String id) => '/api/prescriptions/$id';
}
