const router = require("express").Router();
const { body } = require("express-validator");
const multer = require("multer");
const path = require("path");
const fs = require("fs");
const controller = require("./profile.controller");
const { authenticate } = require("../../middlewares/auth");
const validate = require("../../middlewares/validate");

const uploadDir = path.join(__dirname, "../../../uploads/avatars");
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, `${req.user.id}-${Date.now()}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith("image/")) cb(null, true);
    else cb(new Error("Chỉ chấp nhận file ảnh"), false);
  },
});

router.get("/", authenticate, controller.getProfile);

router.patch(
  "/",
  authenticate,
  upload.single("avatar"),
  [
    body("name").optional().trim().notEmpty().withMessage("Tên không được để trống"),
    body("phone")
      .optional({ nullable: true })
      .custom((val) => !val || /^0\d{9}$/.test(val))
      .withMessage("Số điện thoại không hợp lệ"),
    validate,
  ],
  controller.updateProfile,
);

router.post(
  "/change-password",
  authenticate,
  [
    body("currentPassword").notEmpty().withMessage("Vui lòng nhập mật khẩu hiện tại"),
    body("newPassword")
      .isLength({ min: 6 })
      .withMessage("Mật khẩu mới tối thiểu 6 ký tự"),
    validate,
  ],
  controller.changePassword,
);

module.exports = router;
