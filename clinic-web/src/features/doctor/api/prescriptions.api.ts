import axiosClient from "@/core/http/axios.client";
import { API_ENDPOINTS } from "@/core/constants/api.constants";

export interface PrescriptionItem {
  medicineName: string;
  dosage: string;
  frequency: string;
  duration: string;
  instructions?: string;
  quantity?: string;
}

export interface CreatePrescriptionPayload {
  appointmentId: string;
  diagnosis?: string;
  notes?: string;
  items: PrescriptionItem[];
}

export interface Prescription {
  id: string;
  appointmentId: string;
  doctorId: string;
  patientId: string;
  diagnosis?: string;
  notes?: string;
  createdAt: string;
  items: (PrescriptionItem & { id: string })[];
}

export const createPrescription = async (payload: CreatePrescriptionPayload): Promise<Prescription> => {
  const res = await axiosClient.post(API_ENDPOINTS.PRESCRIPTIONS.CREATE, payload);
  return res.data.data;
};

export const getPrescriptionByAppointment = async (appointmentId: string): Promise<Prescription | null> => {
  try {
    const res = await axiosClient.get(API_ENDPOINTS.PRESCRIPTIONS.BY_APPOINTMENT(appointmentId));
    return res.data.data;
  } catch {
    return null;
  }
};
