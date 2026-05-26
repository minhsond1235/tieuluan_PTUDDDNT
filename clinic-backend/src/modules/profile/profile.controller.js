const svc = require("./profile.service");
const { success } = require("../../utils/response");
const path = require("path");

const getProfile = async (req, res, next) => {
  try {
    const user = await svc.getProfile(req.user.id);
    success(res, user);
  } catch (err) {
    next(err);
  }
};

const updateProfile = async (req, res, next) => {
  try {
    let avatarUrl;
    if (req.file) {
      const baseUrl = `${req.protocol}://${req.get("host")}`;
      avatarUrl = `${baseUrl}/uploads/avatars/${req.file.filename}`;
    }
    const user = await svc.updateProfile(req.user.id, {
      ...req.body,
      avatar: avatarUrl,
    });
    success(res, user, "Cập nhật hồ sơ thành công");
  } catch (err) {
    next(err);
  }
};

const changePassword = async (req, res, next) => {
  try {
    const result = await svc.changePassword(req.user.id, req.body);
    success(res, result);
  } catch (err) {
    next(err);
  }
};

module.exports = { getProfile, updateProfile, changePassword };
