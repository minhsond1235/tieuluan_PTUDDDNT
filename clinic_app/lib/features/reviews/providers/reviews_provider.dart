import 'package:flutter/material.dart';
import '../data/reviews_repository.dart';
import '../data/models/review_model.dart';

class ReviewsProvider extends ChangeNotifier {
  final _repository = ReviewsRepository();

  List<ReviewModel> _doctorReviews = [];
  bool _isSubmitting = false;
  String? _error;

  List<ReviewModel> get doctorReviews => _doctorReviews;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<void> loadDoctorReviews(String doctorId) async {
    try {
      _doctorReviews = await _repository.getDoctorReviews(doctorId);
      notifyListeners();
    } catch (_) {}
  }

  Future<ReviewModel?> submitReview({
    required String appointmentId,
    required int rating,
    String? comment,
  }) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final review = await _repository.createReview(
        appointmentId: appointmentId,
        rating: rating,
        comment: comment,
      );
      _isSubmitting = false;
      notifyListeners();
      return review;
    } catch (e) {
      _isSubmitting = false;
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<ReviewModel?> getAppointmentReview(String appointmentId) async {
    try {
      return await _repository.getAppointmentReview(appointmentId);
    } catch (_) {
      return null;
    }
  }
}
