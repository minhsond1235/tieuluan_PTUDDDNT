import 'package:flutter/material.dart';
import '../data/notifications_repository.dart';
import '../data/models/notification_model.dart';

enum NotificationsStatus { initial, loading, success, error }

class NotificationsProvider extends ChangeNotifier {
  final _repository = NotificationsRepository();

  List<NotificationModel> _notifications = [];
  NotificationsStatus _status = NotificationsStatus.initial;
  String? _error;
  int _unreadCount = 0;
  bool _hasMore = true;
  int _currentPage = 1;

  List<NotificationModel> get notifications => _notifications;
  NotificationsStatus get status => _status;
  String? get error => _error;
  int get unreadCount => _unreadCount;
  bool get hasMore => _hasMore;

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _notifications = [];
    }
    if (_status == NotificationsStatus.loading) return;

    _status = NotificationsStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getNotifications(
        page: _currentPage,
        limit: 20,
      );
      final newItems = result['notifications'] as List<NotificationModel>;
      final pagination = result['pagination'] as Map<String, dynamic>?;

      _notifications.addAll(newItems);
      _currentPage++;
      _hasMore = pagination != null &&
          _currentPage <= ((pagination['totalPages'] as int?) ?? 1);
      _status = NotificationsStatus.success;
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    } catch (e) {
      _status = NotificationsStatus.error;
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> fetchUnreadCount() async {
    final count = await _repository.getUnreadCount();
    if (count != _unreadCount) {
      _unreadCount = count;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1 && !_notifications[idx].isRead) {
        _notifications[idx] = _notifications[idx].copyWith(isRead: true);
        _unreadCount = (_unreadCount - 1).clamp(0, 999);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {}
  }

  // Called by SocketService when a new notification arrives
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    if (!notification.isRead) _unreadCount++;
    notifyListeners();
  }
}
