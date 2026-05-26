export type UserRole = "ADMIN" | "DOCTOR" | "PATIENT";

export interface User {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: UserRole;
  avatar: string | null;
  isActive: boolean;
  createdAt: string;
}
