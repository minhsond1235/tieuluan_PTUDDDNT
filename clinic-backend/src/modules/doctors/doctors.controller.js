const doctorsService = require("./doctors.service");
const { success, paginated } = require("../../utils/response");

const getAll = async (req, res, next) => {
  try {
    const { doctors, pagination } = await doctorsService.getAllDoctors(
      req.query,
    );
    paginated(res, doctors, pagination);
  } catch (err) {
    next(err);
  }
};

const getById = async (req, res, next) => {
  try {
    const doctor = await doctorsService.getDoctorById(req.params.id);
    success(res, doctor);
  } catch (err) {
    next(err);
  }
};

const getAvailableSlots = async (req, res, next) => {
  try {
    const { date } = req.query;
    if (!date)
      return res
        .status(400)
        .json({ success: false, message: "Vui lòng cung cấp ngày (date)" });
    const slots = await doctorsService.getAvailableSlots(req.params.id, date);
    success(res, slots);
  } catch (err) {
    next(err);
  }
};

module.exports = { getAll, getById, getAvailableSlots };
