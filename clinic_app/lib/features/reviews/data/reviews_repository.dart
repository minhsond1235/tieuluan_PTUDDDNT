import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';
import 'models/review_model.dart';

class ReviewsRepository {
  final _client = ApiClient();

  Future<ReviewModel> createReview({
    required String appointmentId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.reviews,
        data: {
          'appointmentId': appointmentId,
          'rating': rating,
          if (comment != null && comment.isNotEmpty) 'comment': comment,
        },
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return ReviewModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      throw Exception(data['message'] ?? 'Đánh giá thất bại');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<List<ReviewModel>> getDoctorReviews(String doctorId,
      {int page = 1, int limit = 10}) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.reviewsByDoctor(doctorId),
        queryParameters: {'page': page, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        final rawData = data['data'];
        return (rawData is List ? rawData : <dynamic>[])
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception(data['message'] ?? 'Không thể tải đánh giá');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<ReviewModel?> getAppointmentReview(String appointmentId) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.reviewByAppointment(appointmentId),
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return ReviewModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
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
