const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");

const createReview = async (patientId, { appointmentId, rating, comment }) => {
  const appointment = await prisma.appointment.findUnique({
    where: { id: appointmentId },
    include: { doctor: true },
  });
  if (!appointment) throw new AppError("Không tìm thấy lịch hẹn", 404);
  if (appointment.patientId !== patientId)
    throw new AppError("Bạn không có quyền đánh giá lịch hẹn này", 403);
  if (appointment.status !== "COMPLETED")
    throw new AppError("Chỉ có thể đánh giá sau khi khám hoàn thành", 400);

  const existing = await prisma.review.findUnique({ where: { appointmentId } });
  if (existing) throw new AppError("Bạn đã đánh giá lịch hẹn này rồi", 409);

  const review = await prisma.review.create({
    data: {
      appointmentId,
      doctorId: appointment.doctorId,
      patientId,
      rating: Number(rating),
      comment: comment || null,
    },
    include: {
      patient: { select: { name: true, avatar: true } },
    },
  });

  // Recalculate doctor rating
  const agg = await prisma.review.aggregate({
    where: { doctorId: appointment.doctorId },
    _avg: { rating: true },
    _count: { rating: true },
  });
  await prisma.doctor.update({
    where: { id: appointment.doctorId },
    data: {
      rating: Math.round((agg._avg.rating ?? 0) * 10) / 10,
      reviewCount: agg._count.rating,
    },
  });

  return review;
};

const getDoctorReviews = async (doctorId, { page = 1, limit = 10 }) => {
  const skip = (page - 1) * limit;
  const where = { doctorId };

  const [reviews, total] = await Promise.all([
    prisma.review.findMany({
      where,
      skip,
      take: Number(limit),
      orderBy: { createdAt: "desc" },
      include: {
        patient: { select: { name: true, avatar: true } },
      },
    }),
    prisma.review.count({ where }),
  ]);

  return {
    reviews,
    pagination: {
      page: Number(page),
      limit: Number(limit),
      total,
      totalPages: Math.ceil(total / limit),
    },
  };
};

const getAppointmentReview = async (appointmentId, patientId) => {
  const review = await prisma.review.findUnique({
    where: { appointmentId },
  });
  if (!review) return null;
  if (review.patientId !== patientId)
    throw new AppError("Không có quyền xem đánh giá này", 403);
  return review;
};

module.exports = { createReview, getDoctorReviews, getAppointmentReview };
