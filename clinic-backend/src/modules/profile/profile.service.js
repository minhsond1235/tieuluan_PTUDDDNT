const bcrypt = require("bcryptjs");
const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");

const getProfile = async (userId) => {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      id: true,
      name: true,
      email: true,
      phone: true,
      role: true,
      avatar: true,
      isEmailVerified: true,
      createdAt: true,
    },
  });
  if (!user) throw new AppError("Không tìm thấy người dùng", 404);
  return user;
};

const updateProfile = async (userId, { name, phone, avatar }) => {
  const data = {};
  if (name !== undefined) data.name = name.trim();
  if (phone !== undefined) data.phone = phone || null;
  if (avatar !== undefined) data.avatar = avatar;

  if (phone) {
    const existing = await prisma.user.findFirst({
      where: { phone, NOT: { id: userId } },
    });
    if (existing) throw new AppError("Số điện thoại đã được sử dụng", 409);
  }

  return prisma.user.update({
    where: { id: userId },
    data,
    select: {
      id: true,
      name: true,
      email: true,
      phone: true,
      role: true,
      avatar: true,
      isEmailVerified: true,
      createdAt: true,
    },
  });
};

const changePassword = async (userId, { currentPassword, newPassword }) => {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) throw new AppError("Không tìm thấy người dùng", 404);

  const isValid = await bcrypt.compare(currentPassword, user.password);
  if (!isValid) throw new AppError("Mật khẩu hiện tại không đúng", 400);

  const hashed = await bcrypt.hash(newPassword, 10);
  await prisma.user.update({ where: { id: userId }, data: { password: hashed } });
  return { message: "Đổi mật khẩu thành công" };
};

module.exports = { getProfile, updateProfile, changePassword };
