import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/data/models/user_model.dart';

class ProfileRepository {
  final _client = ApiClient();

  Future<UserModel> getProfile() async {
    try {
      final response = await _client.dio.get(ApiConstants.profile);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không thể tải hồ sơ');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<UserModel> updateProfile({
    String? name,
    String? phone,
    File? avatarFile,
  }) async {
    try {
      final formData = FormData();
      if (name != null && name.isNotEmpty) formData.fields.add(MapEntry('name', name));
      if (phone != null) formData.fields.add(MapEntry('phone', phone));
      if (avatarFile != null) {
        formData.files.add(MapEntry(
          'avatar',
          await MultipartFile.fromFile(avatarFile.path,
              filename: 'avatar.jpg'),
        ));
      }

      final response = await _client.dio.patch(
        ApiConstants.profile,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Cập nhật thất bại');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.changePassword,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'Đổi mật khẩu thất bại');
      }
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(DioException e) {
    if (e.response?.data is Map) {
      return (e.response!.data as Map)['message'] as String? ?? 'Đã có lỗi xảy ra';
    }
    if (e.type == DioExceptionType.connectionError) return 'Không thể kết nối đến máy chủ';
    return 'Đã có lỗi xảy ra';
  }
}
