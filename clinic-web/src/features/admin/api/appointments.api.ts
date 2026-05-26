import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";
import type {
  Appointment,
  AppointmentFilters,
  AssignAppointmentPayload,
} from "@/shared/types/appointment.types";

interface AppointmentsResponse {
  data: Appointment[];
  pagination: { page: number; limit: number; total: number; totalPages: number };
}

export async function getAdminAppointments(
  params: AppointmentFilters & { page?: number; limit?: number } = {}
): Promise<AppointmentsResponse> {
  const res = await axiosClient.get(API_ENDPOINTS.APPOINTMENTS.ADMIN_LIST, { params });
  return { data: res.data.data, pagination: res.data.pagination };
}

export async function assignAppointment(
  payload: AssignAppointmentPayload
): Promise<Appointment> {
  const res = await axiosClient.post(API_ENDPOINTS.APPOINTMENTS.ADMIN_ASSIGN, payload);
  return res.data.data;
}
