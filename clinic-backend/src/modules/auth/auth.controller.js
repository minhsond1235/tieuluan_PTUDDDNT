const authService = require("./auth.service");
const { success, created } = require("../../utils/response");

const register = async (req, res, next) => {
  try {
    const result = await authService.register(req.body);
    created(res, result, "Đăng ký thành công, vui lòng xác thực email");
  } catch (err) {
    next(err);
  }
};

const verifyEmail = async (req, res, next) => {
  try {
    const result = await authService.verifyEmail(req.body);
    success(res, result, "Xác thực email thành công");
  } catch (err) {
    next(err);
  }
};

const resendVerificationOtp = async (req, res, next) => {
  try {
    const result = await authService.resendVerificationOtp(req.body);
    success(res, result);
  } catch (err) {
    next(err);
  }
};

const forgotPassword = async (req, res, next) => {
  try {
    const result = await authService.forgotPassword(req.body);
    success(res, result);
  } catch (err) {
    next(err);
  }
};

const resetPassword = async (req, res, next) => {
  try {
    const result = await authService.resetPassword(req.body);
    success(res, result, "Đặt lại mật khẩu thành công");
  } catch (err) {
    next(err);
  }
};

const login = async (req, res, next) => {
  try {
    const result = await authService.login(req.body);
    success(res, result, "Đăng nhập thành công");
  } catch (err) {
    next(err);
  }
};

const getMe = async (req, res, next) => {
  try {
    const user = await authService.getMe(req.user.id);
    success(res, user);
  } catch (err) {
    next(err);
  }
};

module.exports = { register, verifyEmail, resendVerificationOtp, forgotPassword, resetPassword, login, getMe };
