const router = require("express").Router();
const { body } = require("express-validator");
const ctrl = require("./schedule.controller");
const { authenticate, authorize } = require("../../middlewares/auth");
const validate = require("../../middlewares/validate");

const scheduleBody = [
  body("dayOfWeek").isInt({ min: 0, max: 6 }).withMessage("Ngày không hợp lệ (0–6)"),
  body("startTime").matches(/^\d{2}:\d{2}$/).withMessage("Giờ bắt đầu không hợp lệ (HH:MM)"),
  body("endTime").matches(/^\d{2}:\d{2}$/).withMessage("Giờ kết thúc không hợp lệ (HH:MM)"),
  body("slotDuration").isInt({ min: 15, max: 120 }).withMessage("Thời lượng slot 15–120 phút"),
  body("maxPatientsPerSlot").isInt({ min: 1, max: 10 }).withMessage("Số bệnh nhân 1–10"),
  validate,
];

router.use(authenticate, authorize("DOCTOR"));

router.get("/", ctrl.getSchedules);
router.post("/", scheduleBody, ctrl.createSchedule);
router.put("/:id", scheduleBody, ctrl.updateSchedule);
router.delete("/:id", ctrl.deleteSchedule);
router.patch("/:id/toggle", ctrl.toggleSchedule);

module.exports = router;
