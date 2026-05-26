import dayjs from "dayjs";
import "dayjs/locale/vi";

dayjs.locale("vi");

export const formatDate = (date: string | Date, format = "DD/MM/YYYY") =>
  dayjs(date).format(format);

export const formatDateTime = (date: string | Date) =>
  dayjs(date).format("DD/MM/YYYY HH:mm");

export const formatTime = (time: string) => {
  if (time.length === 5) return time;
  return time.substring(0, 5);
};

export const todayStr = () => dayjs().format("YYYY-MM-DD");

export const isToday = (date: string) => dayjs(date).isSame(dayjs(), "day");
