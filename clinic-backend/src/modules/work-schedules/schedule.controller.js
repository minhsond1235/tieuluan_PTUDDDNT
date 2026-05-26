const svc = require("./schedule.service");
const { success } = require("../../utils/response");
const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");

const resolveDoctorId = async (userId) => {
  const doctor = await prisma.doctor.findUnique({ where: { userId } });
  if (!doctor) throw new AppError("Không tìm thấy hồ sơ bác sĩ", 404);
  return doctor.id;
};

const getSchedules = async (req, res, next) => {
  try {
    const doctorId = await resolveDoctorId(req.user.id);
    const schedules = await svc.getMySchedules(doctorId);
    success(res, schedules);
  } catch (err) {
    next(err);
  }
};

const createSchedule = async (req, res, next) => {
  try {
    const doctorId = await resolveDoctorId(req.user.id);
    const schedule = await svc.createSchedule(doctorId, req.body);
    success(res, schedule, "Tạo lịch làm việc thành công");
  } catch (err) {
    next(err);
  }
};

const updateSchedule = async (req, res, next) => {
  try {
    const doctorId = await resolveDoctorId(req.user.id);
    const schedule = await svc.updateSchedule(doctorId, req.params.id, req.body);
    success(res, schedule, "Cập nhật lịch làm việc thành công");
  } catch (err) {
    next(err);
  }
};

const deleteSchedule = async (req, res, next) => {
  try {
    const doctorId = await resolveDoctorId(req.user.id);
    await svc.deleteSchedule(doctorId, req.params.id);
    success(res, null, "Xóa lịch làm việc thành công");
  } catch (err) {
    next(err);
  }
};

const toggleSchedule = async (req, res, next) => {
  try {
    const doctorId = await resolveDoctorId(req.user.id);
    const schedule = await svc.toggleSchedule(doctorId, req.params.id);
    success(res, schedule, "Cập nhật trạng thái thành công");
  } catch (err) {
    next(err);
  }
};

module.exports = { getSchedules, createSchedule, updateSchedule, deleteSchedule, toggleSchedule };
