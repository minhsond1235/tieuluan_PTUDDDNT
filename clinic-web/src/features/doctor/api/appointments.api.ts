import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";
import type {
  Appointment,
  AppointmentFilters,
  UpdateStatusPayload,
} from "@/shared/types/appointment.types";

interface AppointmentsResponse {
  data: Appointment[];
  pagination: { page: number; limit: number; total: number; totalPages: number };
}

export async function getDoctorAppointments(
  params: AppointmentFilters & { page?: number; limit?: number } = {}
): Promise<AppointmentsResponse> {
  const res = await axiosClient.get(API_ENDPOINTS.APPOINTMENTS.DOCTOR, { params });
  return { data: res.data.data, pagination: res.data.pagination };
}

export async function updateAppointmentStatus(
  id: string,
  payload: UpdateStatusPayload
): Promise<Appointment> {
  const res = await axiosClient.patch(
    API_ENDPOINTS.APPOINTMENTS.STATUS(id),
    payload
  );
  return res.data.data;
}
