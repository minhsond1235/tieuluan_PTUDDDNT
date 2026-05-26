const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");
const { emitToUser } = require("../../socket");

const createAppointment = async (
  patientId,
  { doctorId, appointmentDate, startTime, notes },
) => {
  const targetDate = new Date(`${appointmentDate}T00:00:00.000Z`);
  const dayOfWeek = targetDate.getUTCDay();

  const schedule = await prisma.workingSchedule.findFirst({
    where: { doctorId, dayOfWeek, isActive: true },
  });
  if (!schedule) throw new AppError("Bác sĩ không làm việc vào ngày này", 400);

  const [h, m] = startTime.split(":").map(Number);
  const endMinutes = h * 60 + m + schedule.slotDuration;
  const endTime = `${String(Math.floor(endMinutes / 60)).padStart(2, "0")}:${String(endMinutes % 60).padStart(2, "0")}`;

  const conflict = await prisma.appointment.findFirst({
    where: {
      doctorId,
      appointmentDate: {
        gte: new Date(new Date(appointmentDate).setHours(0, 0, 0, 0)),
        lte: new Date(new Date(appointmentDate).setHours(23, 59, 59, 999)),
      },
      startTime,
      status: { notIn: ["CANCELLED"] },
    },
  });
  if (conflict)
    throw new AppError("Slot này đã có người đặt, vui lòng chọn giờ khác", 409);

  const appointment = await prisma.appointment.create({
    data: {
      patientId,
      doctorId,
      appointmentDate: new Date(appointmentDate),
      startTime,
      endTime,
      notes,
      status: "CONFIRMED",
    },
    include: {
      doctor: { include: { user: { select: { name: true } } } },
      patient: { select: { name: true, phone: true } },
    },
  });

  const notification = await prisma.notification.create({
    data: {
      userId: patientId,
      appointmentId: appointment.id,
      type: "APPOINTMENT_CONFIRMED",
      title: "Lịch hẹn đã được xác nhận",
      message: `Lịch hẹn với BS. ${appointment.doctor.user.name} lúc ${startTime} ngày ${appointmentDate} đã được xác nhận.`,
    },
  });

  emitToUser(patientId, "notification:new", notification);

  return appointment;
};

const getMyAppointments = async (
  patientId,
  { status, page = 1, limit = 10 },
) => {
  const skip = (page - 1) * limit;
  const where = { patientId, ...(status && { status }) };

  const [appointments, total] = await Promise.all([
    prisma.appointment.findMany({
      where,
      skip,
      take: Number(limit),
      include: {
        doctor: { include: { user: { select: { name: true, avatar: true } } } },
      },
      orderBy: { appointmentDate: "desc" },
    }),
    prisma.appointment.count({ where }),
  ]);

  return {
    appointments,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

const cancelAppointment = async (patientId, appointmentId, { cancelReason } = {}) => {
  const appointment = await prisma.appointment.findUnique({
    where: { id: appointmentId },
  });
  if (!appointment) throw new AppError("Không tìm thấy lịch hẹn", 404);
  if (appointment.patientId !== patientId)
    throw new AppError("Bạn không có quyền hủy lịch này", 403);
  if (["COMPLETED", "CANCELLED"].includes(appointment.status)) {
    throw new AppError("Không thể hủy lịch hẹn này", 400);
  }
  return prisma.appointment.update({
    where: { id: appointmentId },
    data: { status: "CANCELLED", ...(cancelReason && { cancelReason }) },
  });
};

const getDoctorAppointments = async (
  doctorId,
  { date, status, page = 1, limit = 10 },
) => {
  const skip = (page - 1) * limit;
  const where = {
    doctorId,
    ...(status && { status }),
    ...(date && {
      appointmentDate: {
        gte: new Date(new Date(date).setHours(0, 0, 0, 0)),
        lte: new Date(new Date(date).setHours(23, 59, 59, 999)),
      },
    }),
  };

  const [appointments, total] = await Promise.all([
    prisma.appointment.findMany({
      where,
      skip,
      take: Number(limit),
      include: {
        patient: { select: { name: true, phone: true, avatar: true } },
      },
      orderBy: [{ appointmentDate: "asc" }, { startTime: "asc" }],
    }),
    prisma.appointment.count({ where }),
  ]);

  return {
    appointments,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

const updateAppointmentStatus = async (
  doctorId,
  appointmentId,
  { status, doctorNotes },
) => {
  const appointment = await prisma.appointment.findUnique({
    where: { id: appointmentId },
  });
  if (!appointment) throw new AppError("Không tìm thấy lịch hẹn", 404);
  if (appointment.doctorId !== doctorId)
    throw new AppError("Không có quyền", 403);

  const allowed = {
    CONFIRMED: ["IN_PROGRESS", "CANCELLED"],
    IN_PROGRESS: ["COMPLETED"],
  };
  if (!allowed[appointment.status]?.includes(status)) {
    throw new AppError(
      `Không thể chuyển từ ${appointment.status} sang ${status}`,
      400,
    );
  }

  const updated = await prisma.appointment.update({
    where: { id: appointmentId },
    data: { status, ...(doctorNotes && { doctorNotes }) },
  });

  const notifMap = {
    IN_PROGRESS: { type: "APPOINTMENT_CONFIRMED", title: "Đang được khám", message: "Lịch hẹn của bạn đang được thực hiện." },
    COMPLETED: { type: "APPOINTMENT_COMPLETED", title: "Khám hoàn thành", message: "Buổi khám của bạn đã hoàn thành. Cảm ơn bạn đã tin tưởng ClinicBook!" },
    CANCELLED: { type: "APPOINTMENT_CANCELLED", title: "Lịch hẹn đã bị hủy", message: "Lịch hẹn của bạn đã bị hủy." },
  };

  if (notifMap[status]) {
    const notification = await prisma.notification.create({
      data: {
        userId: appointment.patientId,
        appointmentId: appointment.id,
        ...notifMap[status],
      },
    });
    emitToUser(appointment.patientId, "notification:new", notification);
  }

  return updated;
};

const adminAssignAppointment = async ({
  patientId,
  doctorId,
  appointmentDate,
  startTime,
  notes,
}) => {
  const targetDate = new Date(`${appointmentDate}T00:00:00.000Z`);
  const dayOfWeek = targetDate.getUTCDay();
  const schedule = await prisma.workingSchedule.findFirst({
    where: { doctorId, dayOfWeek, isActive: true },
  });
  const slotDuration = schedule?.slotDuration ?? 30;
  const [h, m] = startTime.split(":").map(Number);
  const endMinutes = h * 60 + m + slotDuration;
  const endTime = `${String(Math.floor(endMinutes / 60)).padStart(2, "0")}:${String(endMinutes % 60).padStart(2, "0")}`;

  return prisma.appointment.create({
    data: {
      patientId,
      doctorId,
      appointmentDate: new Date(appointmentDate),
      startTime,
      endTime,
      notes,
      status: "CONFIRMED",
    },
  });
};

const getAdminAppointments = async ({ date, status, page = 1, limit = 10 }) => {
  const skip = (page - 1) * limit;
  const where = {
    ...(status && { status }),
    ...(date && {
      appointmentDate: {
        gte: new Date(new Date(date).setHours(0, 0, 0, 0)),
        lte: new Date(new Date(date).setHours(23, 59, 59, 999)),
      },
    }),
  };

  const [appointments, total] = await Promise.all([
    prisma.appointment.findMany({
      where,
      skip,
      take: Number(limit),
      include: {
        patient: { select: { name: true, phone: true } },
        doctor: { include: { user: { select: { name: true } } } },
      },
      orderBy: [{ appointmentDate: "desc" }, { startTime: "asc" }],
    }),
    prisma.appointment.count({ where }),
  ]);

  return {
    appointments,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

module.exports = {
  createAppointment,
  getMyAppointments,
  cancelAppointment,
  getDoctorAppointments,
  updateAppointmentStatus,
  adminAssignAppointment,
  getAdminAppointments,
};
