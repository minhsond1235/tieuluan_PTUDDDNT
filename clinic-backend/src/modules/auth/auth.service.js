const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const prisma = require("../../config/prisma");
const { AppError } = require("../../middlewares/errorHandler");
const { sendOtpEmail, generateOtp } = require("../../utils/email");

const OTP_TTL_MS = 10 * 60 * 1000; // 10 minutes

const generateTokens = (userId) => {
  const accessToken = jwt.sign({ userId }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || "7d",
  });
  return { accessToken };
};

const register = async ({ name, email, phone, password }) => {
  const existing = await prisma.user.findFirst({
    where: { OR: [{ email }, { phone: phone || undefined }] },
  });
  if (existing) {
    throw new AppError("Email hoặc số điện thoại đã được sử dụng", 409);
  }

  const hashed = await bcrypt.hash(password, 10);
  const otp = generateOtp();
  const expiry = new Date(Date.now() + OTP_TTL_MS);

  await prisma.user.create({
    data: {
      name,
      email,
      phone,
      password: hashed,
      role: "PATIENT",
      emailOtp: otp,
      emailOtpExpiry: expiry,
      isEmailVerified: false,
    },
  });

  await sendOtpEmail(email, otp, "verify");
  return { email, message: "Mã OTP đã được gửi đến email của bạn" };
};

const verifyEmail = async ({ email, otp }) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) throw new AppError("Email không tồn tại", 404);
  if (user.isEmailVerified) throw new AppError("Email đã được xác thực", 400);
  if (!user.emailOtp || user.emailOtp !== otp) {
    throw new AppError("Mã OTP không đúng", 400);
  }
  if (!user.emailOtpExpiry || user.emailOtpExpiry < new Date()) {
    throw new AppError("Mã OTP đã hết hạn", 400);
  }

  const updated = await prisma.user.update({
    where: { email },
    data: {
      isEmailVerified: true,
      emailOtp: null,
      emailOtpExpiry: null,
    },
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

  const tokens = generateTokens(updated.id);
  return { user: updated, ...tokens };
};

const resendVerificationOtp = async ({ email }) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) throw new AppError("Email không tồn tại", 404);
  if (user.isEmailVerified) throw new AppError("Email đã được xác thực", 400);

  const otp = generateOtp();
  const expiry = new Date(Date.now() + OTP_TTL_MS);

  await prisma.user.update({
    where: { email },
    data: { emailOtp: otp, emailOtpExpiry: expiry },
  });

  await sendOtpEmail(email, otp, "verify");
  return { message: "Mã OTP mới đã được gửi" };
};

const forgotPassword = async ({ email }) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user || !user.isActive) {
    // Don't reveal whether email exists
    return { message: "Nếu email tồn tại, mã OTP sẽ được gửi" };
  }

  const otp = generateOtp();
  const expiry = new Date(Date.now() + OTP_TTL_MS);

  await prisma.user.update({
    where: { email },
    data: { resetOtp: otp, resetOtpExpiry: expiry },
  });

  await sendOtpEmail(email, otp, "reset");
  return { email, message: "Mã OTP đã được gửi đến email của bạn" };
};

const resetPassword = async ({ email, otp, newPassword }) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) throw new AppError("Email không tồn tại", 404);
  if (!user.resetOtp || user.resetOtp !== otp) {
    throw new AppError("Mã OTP không đúng", 400);
  }
  if (!user.resetOtpExpiry || user.resetOtpExpiry < new Date()) {
    throw new AppError("Mã OTP đã hết hạn", 400);
  }

  const hashed = await bcrypt.hash(newPassword, 10);
  await prisma.user.update({
    where: { email },
    data: { password: hashed, resetOtp: null, resetOtpExpiry: null },
  });

  return { message: "Đặt lại mật khẩu thành công" };
};

const login = async ({ email, password }) => {
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user || !user.isActive) {
    throw new AppError("Email không tồn tại hoặc tài khoản đã bị khóa", 401);
  }

  const isValid = await bcrypt.compare(password, user.password);
  if (!isValid) {
    throw new AppError("Mật khẩu không đúng", 401);
  }

  let doctorProfile = null;
  if (user.role === "DOCTOR") {
    doctorProfile = await prisma.doctor.findUnique({
      where: { userId: user.id },
      select: { id: true, specialization: true },
    });
  }

  const tokens = generateTokens(user.id);
  const { password: _, emailOtp: __, emailOtpExpiry: ___, resetOtp: ____, resetOtpExpiry: _____, ...userWithoutSensitive } = user;

  return { user: { ...userWithoutSensitive, doctorProfile }, ...tokens };
};

const getMe = async (userId) => {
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
      doctor: {
        select: {
          id: true,
          specialization: true,
          consultationFee: true,
          rating: true,
        },
      },
    },
  });
  if (!user) throw new AppError("Không tìm thấy người dùng", 404);
  return user;
};

module.exports = {
  register,
  verifyEmail,
  resendVerificationOtp,
  forgotPassword,
  resetPassword,
  login,
  getMe,
};
