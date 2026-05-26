import 'package:socket_io_client/socket_io_client.dart' as sio;
import '../constants/api_constants.dart';
import '../storage/local_storage.dart';
import '../../features/notifications/data/models/notification_model.dart';

typedef NotificationCallback = void Function(NotificationModel notification);

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  sio.Socket? _socket;
  NotificationCallback? _onNotification;

  bool get isConnected => _socket?.connected == true;

  Future<void> connect() async {
    if (isConnected) return;

    final token = await LocalStorage.getToken();
    if (token == null) return;

    _socket = sio.io(
      ApiConstants.baseUrl,
      sio.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .build(),
    );

    _socket!.on('connect', (_) {
      // Connected to server
    });

    _socket!.on('notification:new', (data) {
      try {
        final notification = NotificationModel.fromJson(
          Map<String, dynamic>.from(data as Map),
        );
        _onNotification?.call(notification);
      } catch (_) {}
    });

    _socket!.on('disconnect', (_) {
      // Disconnected from server
    });

    _socket!.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void setNotificationCallback(NotificationCallback? callback) {
    _onNotification = callback;
  }
}
