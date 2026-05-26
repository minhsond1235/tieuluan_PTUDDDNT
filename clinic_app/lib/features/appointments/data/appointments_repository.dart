import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import 'models/appointment_model.dart';

class AppointmentsRepository {
  final _client = ApiClient();

  Future<List<AppointmentModel>> getMyAppointments() async {
    try {
      final response =
          await _client.dio.get(ApiConstants.myAppointments);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawData = data['data'];
        return (rawData is List ? rawData : <dynamic>[])
            .map((e) =>
                AppointmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception(data['message']?.toString() ?? 'Không thể tải lịch hẹn');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<AppointmentModel> createAppointment({
    required String doctorId,
    required String appointmentDate,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    try {
      final body = <String, dynamic>{
        'doctorId': doctorId,
        'appointmentDate': appointmentDate,
        'startTime': startTime,
        'endTime': endTime,
      };
      if (notes != null && notes.isNotEmpty) body['notes'] = notes;

      final response = await _client.dio.post(
        ApiConstants.appointments,
        data: body,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return AppointmentModel.fromJson(
            data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không thể đặt lịch hẹn');
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<AppointmentModel> cancelAppointment(String id, {String? cancelReason}) async {
    try {
      final response = await _client.dio.patch(
        ApiConstants.cancelAppointment(id),
        data: cancelReason != null ? {'cancelReason': cancelReason} : null,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return AppointmentModel.fromJson(
            data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Không thể hủy lịch hẹn');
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
