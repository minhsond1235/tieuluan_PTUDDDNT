import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";
import type {
  WorkingSchedule,
  CreateSchedulePayload,
  UpdateSchedulePayload,
} from "@/shared/types/schedule.types";

export async function getSchedules(): Promise<WorkingSchedule[]> {
  const res = await axiosClient.get(API_ENDPOINTS.WORK_SCHEDULES.LIST);
  return res.data.data;
}

export async function createSchedule(
  payload: CreateSchedulePayload
): Promise<WorkingSchedule> {
  const res = await axiosClient.post(API_ENDPOINTS.WORK_SCHEDULES.LIST, payload);
  return res.data.data;
}

export async function updateSchedule(
  id: string,
  payload: UpdateSchedulePayload
): Promise<WorkingSchedule> {
  const res = await axiosClient.put(
    API_ENDPOINTS.WORK_SCHEDULES.DETAIL(id),
    payload
  );
  return res.data.data;
}

export async function deleteSchedule(id: string): Promise<void> {
  await axiosClient.delete(API_ENDPOINTS.WORK_SCHEDULES.DETAIL(id));
}

export async function toggleSchedule(id: string): Promise<WorkingSchedule> {
  const res = await axiosClient.patch(API_ENDPOINTS.WORK_SCHEDULES.TOGGLE(id));
  return res.data.data;
}
