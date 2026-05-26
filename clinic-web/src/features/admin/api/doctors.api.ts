import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";
import type { Doctor, DoctorsListParams, DoctorSlot } from "@/shared/types/doctor.types";

interface DoctorsListResponse {
  data: Doctor[];
  pagination: { page: number; limit: number; total: number; totalPages: number };
}

export async function getDoctors(params: DoctorsListParams = {}): Promise<DoctorsListResponse> {
  const res = await axiosClient.get(API_ENDPOINTS.DOCTORS.LIST, { params });
  return { data: res.data.data, pagination: res.data.pagination };
}

export async function getDoctorById(id: string): Promise<Doctor> {
  const res = await axiosClient.get(API_ENDPOINTS.DOCTORS.DETAIL(id));
  return res.data.data;
}

export async function getDoctorSlots(id: string, date: string): Promise<DoctorSlot[]> {
  const res = await axiosClient.get(API_ENDPOINTS.DOCTORS.SLOTS(id), { params: { date } });
  return res.data.data?.slots ?? [];
}
