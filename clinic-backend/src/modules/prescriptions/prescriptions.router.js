const router = require("express").Router();
const ctrl = require("./prescriptions.controller");
const { authenticate, authorize } = require("../../middlewares/auth");

// Patient: get all my prescriptions
router.get("/my", authenticate, authorize("PATIENT"), ctrl.getPatientPrescriptions);

// Patient or Doctor: get prescription by appointment
router.get(
  "/appointment/:appointmentId",
  authenticate,
  authorize("PATIENT", "DOCTOR"),
  ctrl.getPrescriptionByAppointment,
);

// Patient or Doctor: get prescription by id
router.get("/:id", authenticate, authorize("PATIENT", "DOCTOR"), ctrl.getPrescriptionById);

// Doctor: create prescription
router.post("/", authenticate, authorize("DOCTOR"), ctrl.createPrescription);

module.exports = router;
