const router = require("express").Router();
const controller = require("./doctors.controller");

router.get("/", controller.getAll);
router.get("/:id", controller.getById);
router.get("/:id/slots", controller.getAvailableSlots);

module.exports = router;
