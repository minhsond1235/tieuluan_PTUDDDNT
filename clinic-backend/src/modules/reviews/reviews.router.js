const router = require("express").Router();
const { body } = require("express-validator");
const controller = require("./reviews.controller");
const { authenticate, authorize } = require("../../middlewares/auth");
const validate = require("../../middlewares/validate");

router.post(
  "/",
  authenticate,
  authorize("PATIENT"),
  [
    body("appointmentId").notEmpty().withMessage("appointmentId là bắt buộc"),
    body("rating")
      .isInt({ min: 1, max: 5 })
      .withMessage("Đánh giá phải từ 1 đến 5 sao"),
    body("comment").optional().trim(),
    validate,
  ],
  controller.createReview,
);

router.get("/doctor/:doctorId", controller.getDoctorReviews);

router.get(
  "/appointment/:appointmentId",
  authenticate,
  controller.getAppointmentReview,
);

module.exports = router;
