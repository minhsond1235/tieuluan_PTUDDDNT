import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/local_storage.dart';
import 'models/user_model.dart';

class AuthRepository {
  final _client = ApiClient();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final responseData = data['data'];
        if (responseData == null) {
          throw Exception('Phản hồi không hợp lệ từ máy chủ');
        }
        final dataMap = responseData as Map<String, dynamic>;

        final token = dataMap['token']?.toString() ??
            dataMap['accessToken']?.toString() ??
            '';
        if (token.isEmpty) {
          throw Exception('Không nhận được token xác thực');
        }

        final userJson = dataMap['user'] as Map<String, dynamic>?;
        if (userJson == null) {
          throw Exception('Không nhận được thông tin người dùng');
        }
        final user = UserModel.fromJson(userJson);
        await LocalStorage.saveToken(token);
        await LocalStorage.saveUser(user.toJson());
        return {'token': token, 'user': user};
      }
      throw Exception(data['message']?.toString() ?? 'Đăng nhập thất bại');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.register,
        data: {'name': name, 'email': email, 'phone': phone, 'password': password},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final responseData = (data['data'] as Map<String, dynamic>?) ?? {};
        return {'email': responseData['email'] ?? email};
      }
      throw Exception(data['message'] ?? 'Đăng ký thất bại');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String email, String otp) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.verifyEmail,
        data: {'email': email, 'otp': otp},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final responseData = data['data'] as Map<String, dynamic>;
        final token = responseData['accessToken']?.toString() ??
            responseData['token']?.toString() ?? '';
        final user = UserModel.fromJson(responseData['user'] as Map<String, dynamic>);
        await LocalStorage.saveToken(token);
        await LocalStorage.saveUser(user.toJson());
        return {'token': token, 'user': user};
      }
      throw Exception(data['message'] ?? 'Xác thực thất bại');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<void> resendOtp(String email) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.resendOtp,
        data: {'email': email},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Gửi lại OTP thất bại');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Yêu cầu thất bại');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.resetPassword,
        data: {'email': email, 'otp': otp, 'newPassword': newPassword},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Đặt lại mật khẩu thất bại');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _client.dio.get(ApiConstants.me);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final userJson = data['data'] as Map<String, dynamic>?;
        if (userJson == null) throw Exception('Không nhận được thông tin người dùng');
        return UserModel.fromJson(userJson);
      }
      throw Exception(data['message']?.toString() ?? 'Không thể lấy thông tin');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  String _handleDioError(DioException e) {
    if (e.response?.data is Map) {
      return (e.response!.data as Map)['message'] as String? ?? 'Đã có lỗi xảy ra';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Kết nối quá thời gian, vui lòng thử lại';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối đến máy chủ';
    }
    return 'Đã có lỗi xảy ra';
  }
}
