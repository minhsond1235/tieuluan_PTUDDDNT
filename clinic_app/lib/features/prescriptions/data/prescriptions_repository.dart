import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import 'models/prescription_model.dart';

class PrescriptionsRepository {
  final _client = ApiClient();

  Future<Map<String, dynamic>> getMyPrescriptions({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.myPrescriptions,
        queryParameters: {'page': page, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawList = data['prescriptions'] as List<dynamic>? ?? [];
        return {
          'prescriptions': rawList
              .map((e) => PrescriptionModel.fromJson(e as Map<String, dynamic>))
              .toList(),
          'pagination': data['pagination'],
        };
      }
      throw Exception(data['message'] ?? 'Không thể tải đơn thuốc');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<PrescriptionModel> getPrescriptionByAppointment(String appointmentId) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.prescriptionByAppointment(appointmentId),
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return PrescriptionModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không tìm thấy đơn thuốc');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<PrescriptionModel> getPrescriptionById(String id) async {
    try {
      final response = await _client.dio.get(ApiConstants.prescriptionById(id));
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return PrescriptionModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không tìm thấy đơn thuốc');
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
