const router = require("express").Router();

router.use("/auth", require("../modules/auth/auth.router"));
router.use("/doctors", require("../modules/doctors/doctors.router"));
router.use("/appointments", require("../modules/appointments/appointments.router"));
router.use("/work-schedules", require("../modules/work-schedules/schedule.router"));
router.use("/notifications", require("../modules/notifications/notifications.router"));
router.use("/prescriptions", require("../modules/prescriptions/prescriptions.router"));
router.use("/profile", require("../modules/profile/profile.router"));
router.use("/reviews", require("../modules/reviews/reviews.router"));

module.exports = router;
