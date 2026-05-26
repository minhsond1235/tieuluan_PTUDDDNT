const jwt = require("jsonwebtoken");
const prisma = require("../config/prisma");
const { AppError } = require("./errorHandler");

const authenticate = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      throw new AppError("Vui lòng đăng nhập", 401);
    }

    const token = authHeader.split(" ")[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    const user = await prisma.user.findUnique({
      where: { id: decoded.userId },
      select: { id: true, name: true, email: true, role: true, isActive: true },
    });

    if (!user || !user.isActive) {
      throw new AppError("Tài khoản không tồn tại hoặc đã bị khóa", 401);
    }

    req.user = user;
    next();
  } catch (err) {
    if (err.name === "JsonWebTokenError") {
      return next(new AppError("Token không hợp lệ", 401));
    }
    if (err.name === "TokenExpiredError") {
      return next(
        new AppError("Token đã hết hạn, vui lòng đăng nhập lại", 401),
      );
    }
    next(err);
  }
};

const authorize = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return next(
        new AppError("Bạn không có quyền thực hiện hành động này", 403),
      );
    }
    next();
  };
};

module.exports = { authenticate, authorize };
