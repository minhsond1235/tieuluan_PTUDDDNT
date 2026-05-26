const svc = require("./notifications.service");
const { success, paginated } = require("../../utils/response");

const getNotifications = async (req, res, next) => {
  try {
    const { notifications, pagination } = await svc.getNotifications(
      req.user.id,
      req.query
    );
    paginated(res, notifications, pagination);
  } catch (err) {
    next(err);
  }
};

const getUnreadCount = async (req, res, next) => {
  try {
    const result = await svc.getUnreadCount(req.user.id);
    success(res, result);
  } catch (err) {
    next(err);
  }
};

const markAllAsRead = async (req, res, next) => {
  try {
    const result = await svc.markAllAsRead(req.user.id);
    success(res, result, "Đã đọc tất cả thông báo");
  } catch (err) {
    next(err);
  }
};

const markAsRead = async (req, res, next) => {
  try {
    const notification = await svc.markAsRead(req.user.id, req.params.id);
    success(res, notification, "Đã đánh dấu đã đọc");
  } catch (err) {
    next(err);
  }
};

module.exports = { getNotifications, getUnreadCount, markAllAsRead, markAsRead };
