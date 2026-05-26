import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";
import type { User } from "@/shared/types/user.types";

interface LoginPayload {
  email: string;
  password: string;
}

interface LoginResponse {
  user: User;
  token: string;
}

export async function login(payload: LoginPayload): Promise<LoginResponse> {
  const res = await axiosClient.post(API_ENDPOINTS.AUTH.LOGIN, payload);
  const { user, accessToken } = res.data.data;
  return { user, token: accessToken };
}

export async function getMe(): Promise<User> {
  const res = await axiosClient.get(API_ENDPOINTS.AUTH.ME);
  return res.data.data;
}
