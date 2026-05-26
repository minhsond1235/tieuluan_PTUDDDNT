const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");

const getMySchedules = async (doctorId) => {
  return prisma.workingSchedule.findMany({
    where: { doctorId },
    orderBy: [{ dayOfWeek: "asc" }, { startTime: "asc" }],
  });
};

const createSchedule = async (doctorId, { dayOfWeek, startTime, endTime, slotDuration, maxPatientsPerSlot }) => {
  const existing = await prisma.workingSchedule.findFirst({
    where: { doctorId, dayOfWeek, startTime },
  });
  if (existing) throw new AppError("Lịch làm việc này đã tồn tại", 409);

  return prisma.workingSchedule.create({
    data: { doctorId, dayOfWeek, startTime, endTime, slotDuration, maxPatientsPerSlot },
  });
};

const updateSchedule = async (doctorId, id, data) => {
  const schedule = await prisma.workingSchedule.findUnique({ where: { id } });
  if (!schedule) throw new AppError("Không tìm thấy lịch làm việc", 404);
  if (schedule.doctorId !== doctorId) throw new AppError("Không có quyền", 403);

  return prisma.workingSchedule.update({ where: { id }, data });
};

const deleteSchedule = async (doctorId, id) => {
  const schedule = await prisma.workingSchedule.findUnique({ where: { id } });
  if (!schedule) throw new AppError("Không tìm thấy lịch làm việc", 404);
  if (schedule.doctorId !== doctorId) throw new AppError("Không có quyền", 403);

  await prisma.workingSchedule.delete({ where: { id } });
};

const toggleSchedule = async (doctorId, id) => {
  const schedule = await prisma.workingSchedule.findUnique({ where: { id } });
  if (!schedule) throw new AppError("Không tìm thấy lịch làm việc", 404);
  if (schedule.doctorId !== doctorId) throw new AppError("Không có quyền", 403);

  return prisma.workingSchedule.update({
    where: { id },
    data: { isActive: !schedule.isActive },
  });
};

module.exports = { getMySchedules, createSchedule, updateSchedule, deleteSchedule, toggleSchedule };
