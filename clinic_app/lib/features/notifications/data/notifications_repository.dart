import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import 'models/notification_model.dart';

class NotificationsRepository {
  final _client = ApiClient();

  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.notifications,
        queryParameters: {'page': page, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawList = data['data'] as List<dynamic>? ?? [];
        final notifications = rawList
            .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {
          'notifications': notifications,
          'pagination': data['pagination'],
        };
      }
      throw Exception(data['message'] ?? 'Không thể tải thông báo');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _client.dio.get(ApiConstants.notificationsUnreadCount);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return (data['data'] as Map<String, dynamic>?)?['count'] as int? ?? 0;
      }
      return 0;
    } on DioException {
      return 0;
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _client.dio.patch(ApiConstants.notificationMarkRead(id));
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _client.dio.patch(ApiConstants.notificationsReadAll);
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(DioException e) {
    if (e.response?.data is Map) {
      return (e.response!.data as Map)['message'] as String? ?? 'Đã có lỗi xảy ra';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối đến máy chủ';
    }
    return 'Đã có lỗi xảy ra';
  }
}
