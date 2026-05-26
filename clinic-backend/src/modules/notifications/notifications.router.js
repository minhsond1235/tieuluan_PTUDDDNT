const router = require("express").Router();
const ctrl = require("./notifications.controller");
const { authenticate } = require("../../middlewares/auth");

router.use(authenticate);

router.get("/", ctrl.getNotifications);
router.get("/unread-count", ctrl.getUnreadCount);
router.patch("/read-all", ctrl.markAllAsRead);
router.patch("/:id/read", ctrl.markAsRead);

module.exports = router;
