const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");

const getAllDoctors = async ({ specialization, page = 1, limit = 10 }) => {
  const skip = (page - 1) * limit;
  const where = {
    isAvailable: true,
    ...(specialization && {
      specialization: { contains: specialization, mode: "insensitive" },
    }),
  };

  const [doctors, total] = await Promise.all([
    prisma.doctor.findMany({
      where,
      skip,
      take: Number(limit),
      select: {
        id: true,
        specialization: true,
        consultationFee: true,
        experienceYears: true,
        rating: true,
        reviewCount: true,
        clinicAddress: true,
        user: { select: { name: true, avatar: true } },
      },
      orderBy: { rating: "desc" },
    }),
    prisma.doctor.count({ where }),
  ]);

  return {
    doctors,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

const getDoctorById = async (doctorId) => {
  const doctor = await prisma.doctor.findUnique({
    where: { id: doctorId },
    include: {
      user: { select: { name: true, email: true, phone: true, avatar: true } },
      workingSchedules: {
        where: { isActive: true },
        orderBy: { dayOfWeek: "asc" },
      },
    },
  });
  if (!doctor) throw new AppError("Không tìm thấy bác sĩ", 404);
  return doctor;
};

const getAvailableSlots = async (doctorId, date) => {
  // Parse as UTC to match how appointments are stored (new Date("YYYY-MM-DD") = UTC midnight)
  const startOfDay = new Date(`${date}T00:00:00.000Z`);
  const endOfDay = new Date(`${date}T23:59:59.999Z`);
  const dayOfWeek = startOfDay.getUTCDay(); // Use UTC day to be timezone-safe

  const schedule = await prisma.workingSchedule.findFirst({
    where: { doctorId, dayOfWeek, isActive: true },
  });
  if (!schedule)
    return { slots: [], message: "Bác sĩ không làm việc ngày này" };

  const booked = await prisma.appointment.findMany({
    where: {
      doctorId,
      appointmentDate: { gte: startOfDay, lte: endOfDay },
      status: { notIn: ["CANCELLED"] },
    },
    select: { startTime: true },
  });

  const bookedTimes = new Set(booked.map((a) => a.startTime));
  const slots = generateTimeSlots(
    schedule.startTime,
    schedule.endTime,
    schedule.slotDuration,
  );

  return {
    date,
    doctorId,
    slots: slots.map((slot) => ({
      startTime: slot.startTime,
      endTime: slot.endTime,
      isAvailable: !bookedTimes.has(slot.startTime),
    })),
  };
};

const generateTimeSlots = (startTime, endTime, duration) => {
  const slots = [];
  const [sh, sm] = startTime.split(":").map(Number);
  const [eh, em] = endTime.split(":").map(Number);
  let current = sh * 60 + sm;
  const end = eh * 60 + em;

  while (current + duration <= end) {
    const s = `${String(Math.floor(current / 60)).padStart(2, "0")}:${String(current % 60).padStart(2, "0")}`;
    const e = `${String(Math.floor((current + duration) / 60)).padStart(2, "0")}:${String((current + duration) % 60).padStart(2, "0")}`;
    slots.push({ startTime: s, endTime: e });
    current += duration;
  }
  return slots;
};

module.exports = { getAllDoctors, getDoctorById, getAvailableSlots };
