export const API_BASE_URL = "http://localhost:3000";

export const API_ENDPOINTS = {
  AUTH: {
    LOGIN: "/api/auth/login",
    ME: "/api/auth/me",
  },
  DOCTORS: {
    LIST: "/api/doctors",
    DETAIL: (id: string) => `/api/doctors/${id}`,
    SLOTS: (id: string) => `/api/doctors/${id}/slots`,
  },
  WORK_SCHEDULES: {
    LIST: "/api/work-schedules",
    DETAIL: (id: string) => `/api/work-schedules/${id}`,
    TOGGLE: (id: string) => `/api/work-schedules/${id}/toggle`,
  },
  APPOINTMENTS: {
    DOCTOR: "/api/appointments/doctor",
    ADMIN_LIST: "/api/appointments/admin",
    ADMIN_ASSIGN: "/api/appointments/admin/assign",
    STATUS: (id: string) => `/api/appointments/${id}/status`,
  },
  PRESCRIPTIONS: {
    CREATE: "/api/prescriptions",
    BY_APPOINTMENT: (appointmentId: string) => `/api/prescriptions/appointment/${appointmentId}`,
    BY_ID: (id: string) => `/api/prescriptions/${id}`,
  },
};
