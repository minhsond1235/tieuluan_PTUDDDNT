const svc = require("./appointments.service");
const { success, created, paginated } = require("../../utils/response");
const prisma = require("../../config/prisma");

const create = async (req, res, next) => {
  try {
    const appt = await svc.createAppointment(req.user.id, req.body);
    created(res, appt, "Đặt lịch hẹn thành công");
  } catch (err) {
    next(err);
  }
};

const getMyAppointments = async (req, res, next) => {
  try {
    const { appointments, pagination } = await svc.getMyAppointments(
      req.user.id,
      req.query,
    );
    paginated(res, appointments, pagination);
  } catch (err) {
    next(err);
  }
};

const cancel = async (req, res, next) => {
  try {
    const appt = await svc.cancelAppointment(req.user.id, req.params.id, req.body);
    success(res, appt, "Hủy lịch hẹn thành công");
  } catch (err) {
    next(err);
  }
};

const getDoctorAppointments = async (req, res, next) => {
  try {
    const doctor = await prisma.doctor.findUnique({
      where: { userId: req.user.id },
    });
    if (!doctor)
      return res
        .status(404)
        .json({ success: false, message: "Không tìm thấy hồ sơ bác sĩ" });
    const { appointments, pagination } = await svc.getDoctorAppointments(
      doctor.id,
      req.query,
    );
    paginated(res, appointments, pagination);
  } catch (err) {
    next(err);
  }
};

const updateStatus = async (req, res, next) => {
  try {
    const doctor = await prisma.doctor.findUnique({
      where: { userId: req.user.id },
    });
    const appt = await svc.updateAppointmentStatus(
      doctor.id,
      req.params.id,
      req.body,
    );
    success(res, appt, "Cập nhật trạng thái thành công");
  } catch (err) {
    next(err);
  }
};

const adminAssign = async (req, res, next) => {
  try {
    const appt = await svc.adminAssignAppointment(req.body);
    created(res, appt, "Gán lịch hẹn thành công");
  } catch (err) {
    next(err);
  }
};

const getAdminAppointments = async (req, res, next) => {
  try {
    const { appointments, pagination } = await svc.getAdminAppointments(req.query);
    paginated(res, appointments, pagination);
  } catch (err) {
    next(err);
  }
};

module.exports = {
  create,
  getMyAppointments,
  cancel,
  getDoctorAppointments,
  updateStatus,
  adminAssign,
  getAdminAppointments,
};
