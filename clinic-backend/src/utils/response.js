const success = (
  res,
  data = null,
  message = "Thành công",
  statusCode = 200,
) => {
  return res.status(statusCode).json({
    success: true,
    message,
    data,
  });
};

const created = (res, data = null, message = "Tạo thành công") => {
  return success(res, data, message, 201);
};

const paginated = (res, data, pagination, message = "Thành công") => {
  return res.status(200).json({
    success: true,
    message,
    data,
    pagination,
  });
};

module.exports = { success, created, paginated };
