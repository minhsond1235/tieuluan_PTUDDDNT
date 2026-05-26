const router = require("express").Router();
const { body } = require("express-validator");
const controller = require("./auth.controller");
const { authenticate } = require("../../middlewares/auth");
const validate = require("../../middlewares/validate");

router.post(
  "/register",
  [
    body("name").trim().notEmpty().withMessage("Tên không được để trống"),
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    body("password")
      .isLength({ min: 6 })
      .withMessage("Mật khẩu tối thiểu 6 ký tự"),
    body("phone")
      .optional()
      .isMobilePhone("vi-VN")
      .withMessage("Số điện thoại không hợp lệ"),
    validate,
  ],
  controller.register,
);

router.post(
  "/verify-email",
  [
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    body("otp").isLength({ min: 6, max: 6 }).withMessage("OTP không hợp lệ"),
    validate,
  ],
  controller.verifyEmail,
);

router.post(
  "/resend-otp",
  [
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    validate,
  ],
  controller.resendVerificationOtp,
);

router.post(
  "/forgot-password",
  [
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    validate,
  ],
  controller.forgotPassword,
);

router.post(
  "/reset-password",
  [
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    body("otp").isLength({ min: 6, max: 6 }).withMessage("OTP không hợp lệ"),
    body("newPassword")
      .isLength({ min: 6 })
      .withMessage("Mật khẩu tối thiểu 6 ký tự"),
    validate,
  ],
  controller.resetPassword,
);

router.post(
  "/login",
  [
    body("email").isEmail().withMessage("Email không hợp lệ").normalizeEmail(),
    body("password").notEmpty().withMessage("Mật khẩu không được để trống"),
    validate,
  ],
  controller.login,
);

router.get("/me", authenticate, controller.getMe);

module.exports = router;
