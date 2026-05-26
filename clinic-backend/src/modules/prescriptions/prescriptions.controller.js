const service = require("./prescriptions.service");

const createPrescription = async (req, res, next) => {
  try {
    const prescription = await service.createPrescription(req.user.id, req.body);
    res.status(201).json({ success: true, data: prescription });
  } catch (err) {
    next(err);
  }
};

const getPrescriptionByAppointment = async (req, res, next) => {
  try {
    const prescription = await service.getPrescriptionByAppointment(
      req.params.appointmentId,
      req.user.id,
      req.user.role,
    );
    res.json({ success: true, data: prescription });
  } catch (err) {
    next(err);
  }
};

const getPrescriptionById = async (req, res, next) => {
  try {
    const prescription = await service.getPrescriptionById(
      req.params.id,
      req.user.id,
      req.user.role,
    );
    res.json({ success: true, data: prescription });
  } catch (err) {
    next(err);
  }
};

const getPatientPrescriptions = async (req, res, next) => {
  try {
    const result = await service.getPatientPrescriptions(req.user.id, req.query);
    res.json({ success: true, ...result });
  } catch (err) {
    next(err);
  }
};

module.exports = {
  createPrescription,
  getPrescriptionByAppointment,
  getPrescriptionById,
  getPatientPrescriptions,
};
