const svc = require("./reviews.service");
const { success, created, paginated } = require("../../utils/response");

const createReview = async (req, res, next) => {
  try {
    const review = await svc.createReview(req.user.id, req.body);
    created(res, review, "Đánh giá thành công");
  } catch (err) {
    next(err);
  }
};

const getDoctorReviews = async (req, res, next) => {
  try {
    const { reviews, pagination } = await svc.getDoctorReviews(
      req.params.doctorId,
      req.query,
    );
    paginated(res, reviews, pagination);
  } catch (err) {
    next(err);
  }
};

const getAppointmentReview = async (req, res, next) => {
  try {
    const review = await svc.getAppointmentReview(
      req.params.appointmentId,
      req.user.id,
    );
    success(res, review);
  } catch (err) {
    next(err);
  }
};

module.exports = { createReview, getDoctorReviews, getAppointmentReview };
