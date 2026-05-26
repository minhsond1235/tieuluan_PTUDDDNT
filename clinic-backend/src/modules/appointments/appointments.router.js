const router = require("express").Router();
const { body } = require("express-validator");
const ctrl = require("./appointments.controller");
const { authenticate, authorize } = require("../../middlewares/auth");
const validate = require("../../middlewares/validate");

router.post(
  "/",
  authenticate,
  authorize("PATIENT"),
  [
    body("doctorId").notEmpty().withMessage("Vui lòng chọn bác sĩ"),
    body("appointmentDate")
      .isISO8601()
      .withMessage("Ngày không hợp lệ (YYYY-MM-DD)"),
    body("startTime")
      .matches(/^\d{2}:\d{2}$/)
      .withMessage("Giờ không hợp lệ (HH:MM)"),
    body("notes").optional().isString(),
    validate,
  ],
  ctrl.create,
);

router.get("/my", authenticate, authorize("PATIENT"), ctrl.getMyAppointments);
router.patch("/:id/cancel", authenticate, authorize("PATIENT"), ctrl.cancel);
router.get(
  "/doctor",
  authenticate,
  authorize("DOCTOR"),
  ctrl.getDoctorAppointments,
);
router.patch(
  "/:id/status",
  authenticate,
  authorize("DOCTOR"),
  [
    body("status")
      .isIn(["IN_PROGRESS", "COMPLETED", "CANCELLED"])
      .withMessage("Trạng thái không hợp lệ"),
    body("doctorNotes").optional().isString(),
    validate,
  ],
  ctrl.updateStatus,
);

router.get("/admin", authenticate, authorize("ADMIN"), ctrl.getAdminAppointments);

router.post(
  "/admin/assign",
  authenticate,
  authorize("ADMIN"),
  [
    body("patientId").notEmpty(),
    body("doctorId").notEmpty(),
    body("appointmentDate").isISO8601(),
    body("startTime").matches(/^\d{2}:\d{2}$/),
    validate,
  ],
  ctrl.adminAssign,
);

module.exports = router;
