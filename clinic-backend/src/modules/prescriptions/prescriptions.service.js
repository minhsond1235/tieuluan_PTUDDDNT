const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");
const { emitToUser } = require("../../socket");

const createPrescription = async (doctorUserId, { appointmentId, diagnosis, notes, items }) => {
  // Resolve doctor profile from user id
  const doctorProfile = await prisma.doctor.findUnique({ where: { userId: doctorUserId } });
  if (!doctorProfile) throw new AppError("Không tìm thấy hồ sơ bác sĩ", 404);

  const appointment = await prisma.appointment.findUnique({
    where: { id: appointmentId },
    include: { patient: { select: { name: true } }, doctor: { include: { user: { select: { name: true } } } } },
  });
  if (!appointment) throw new AppError("Không tìm thấy lịch hẹn", 404);
  if (appointment.doctorId !== doctorProfile.id) throw new AppError("Không có quyền", 403);
  if (!["IN_PROGRESS", "COMPLETED"].includes(appointment.status)) {
    throw new AppError("Chỉ có thể kê đơn cho lịch đang khám hoặc đã hoàn thành", 400);
  }

  const existing = await prisma.prescription.findUnique({ where: { appointmentId } });
  if (existing) throw new AppError("Lịch hẹn này đã có đơn thuốc", 409);

  if (!items || items.length === 0) throw new AppError("Đơn thuốc phải có ít nhất một thuốc", 400);

  const prescription = await prisma.prescription.create({
    data: {
      appointmentId,
      doctorId: doctorProfile.id,
      patientId: appointment.patientId,
      diagnosis,
      notes,
      items: {
        create: items.map((item) => ({
          medicineName: item.medicineName,
          dosage: item.dosage,
          frequency: item.frequency,
          duration: item.duration,
          instructions: item.instructions ?? null,
          quantity: item.quantity ?? null,
        })),
      },
    },
    include: {
      items: true,
      doctor: { include: { user: { select: { name: true } } } },
    },
  });

  const notification = await prisma.notification.create({
    data: {
      userId: appointment.patientId,
      appointmentId,
      type: "PRESCRIPTION_CREATED",
      title: "Đơn thuốc mới",
      message: `BS. ${appointment.doctor.user.name} đã kê đơn thuốc cho lịch khám ngày ${appointment.appointmentDate.toISOString().substring(0, 10)}.`,
    },
  });
  emitToUser(appointment.patientId, "notification:new", notification);

  return prescription;
};

const getPrescriptionByAppointment = async (appointmentId, userId, role) => {
  const prescription = await prisma.prescription.findUnique({
    where: { appointmentId },
    include: {
      items: true,
      doctor: { include: { user: { select: { name: true, avatar: true } } } },
      patient: { select: { name: true, phone: true } },
      appointment: { select: { appointmentDate: true, startTime: true } },
    },
  });
  if (!prescription) throw new AppError("Không tìm thấy đơn thuốc", 404);

  if (role === "PATIENT" && prescription.patientId !== userId) throw new AppError("Không có quyền", 403);
  if (role === "DOCTOR") {
    const doc = await prisma.doctor.findUnique({ where: { userId } });
    if (!doc || prescription.doctorId !== doc.id) throw new AppError("Không có quyền", 403);
  }

  return prescription;
};

const getPrescriptionById = async (id, userId, role) => {
  const prescription = await prisma.prescription.findUnique({
    where: { id },
    include: {
      items: true,
      doctor: { include: { user: { select: { name: true, avatar: true } } } },
      patient: { select: { name: true, phone: true } },
      appointment: { select: { appointmentDate: true, startTime: true } },
    },
  });
  if (!prescription) throw new AppError("Không tìm thấy đơn thuốc", 404);

  if (role === "PATIENT" && prescription.patientId !== userId) throw new AppError("Không có quyền", 403);
  if (role === "DOCTOR") {
    const doc = await prisma.doctor.findUnique({ where: { userId } });
    if (!doc || prescription.doctorId !== doc.id) throw new AppError("Không có quyền", 403);
  }

  return prescription;
};

const getPatientPrescriptions = async (patientId, { page = 1, limit = 10 }) => {
  const skip = (page - 1) * limit;

  const [prescriptions, total] = await Promise.all([
    prisma.prescription.findMany({
      where: { patientId },
      skip,
      take: Number(limit),
      include: {
        items: true,
        doctor: { include: { user: { select: { name: true, avatar: true } } } },
        appointment: { select: { appointmentDate: true, startTime: true } },
      },
      orderBy: { createdAt: "desc" },
    }),
    prisma.prescription.count({ where: { patientId } }),
  ]);

  return {
    prescriptions,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

module.exports = {
  createPrescription,
  getPrescriptionByAppointment,
  getPrescriptionById,
  getPatientPrescriptions,
};
