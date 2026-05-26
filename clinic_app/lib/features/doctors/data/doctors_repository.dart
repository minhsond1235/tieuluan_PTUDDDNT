import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import 'models/doctor_model.dart';

class DoctorsRepository {
  final _client = ApiClient();

  Future<Map<String, dynamic>> getDoctors({
    int page = 1,
    int limit = 10,
    String? specialization,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'limit': limit};
      if (specialization != null && specialization.isNotEmpty) {
        params['specialization'] = specialization;
      }
      final response = await _client.dio.get(
        ApiConstants.doctors,
        queryParameters: params,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawData = data['data'];
        final list = (rawData is List ? rawData : <dynamic>[])
            .map((e) => DoctorModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {'doctors': list, 'pagination': data['pagination']};
      }
      throw Exception(data['message']?.toString() ?? 'Không thể tải danh sách bác sĩ');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<DoctorModel> getDoctorById(String id) async {
    try {
      final response =
          await _client.dio.get(ApiConstants.doctorById(id));
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return DoctorModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không thể tải thông tin bác sĩ');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<List<SlotModel>> getDoctorSlots(
      String doctorId, String date) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.doctorSlots(doctorId),
        queryParameters: {'date': date},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawData = data['data'];
        // API may return { data: [...] } or { data: { slots: [...], date: "..." } }
        List<dynamic> slotList;
        if (rawData is List) {
          slotList = rawData;
        } else if (rawData is Map) {
          final inner = rawData['slots'] ?? rawData['data'] ?? [];
          slotList = inner is List ? inner : [];
        } else {
          slotList = [];
        }
        return slotList
            .map((e) => SlotModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception(data['message']?.toString() ?? 'Không thể tải lịch làm việc');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  String _handleDioError(DioException e) {
    if (e.response?.data is Map) {
      return (e.response!.data as Map)['message'] as String? ??
          'Đã có lỗi xảy ra';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Không thể kết nối đến máy chủ';
    }
    return 'Đã có lỗi xảy ra';
  }
}
