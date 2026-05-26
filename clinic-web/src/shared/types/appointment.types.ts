export type AppointmentStatus =
  | "PENDING"
  | "CONFIRMED"
  | "IN_PROGRESS"
  | "COMPLETED"
  | "CANCELLED";

export interface Appointment {
  id: string;
  patientId: string;
  doctorId: string;
  appointmentDate: string;
  startTime: string;
  endTime: string;
  status: AppointmentStatus;
  notes: string | null;
  doctorNotes: string | null;
  patient: {
    name: string;
    phone: string;
  };
  doctor: {
    user: {
      name: string;
    };
  };
}

export interface AppointmentFilters {
  date?: string;
  status?: AppointmentStatus | "";
}

export interface AssignAppointmentPayload {
  patientId: string;
  doctorId: string;
  appointmentDate: string;
  startTime: string;
  endTime: string;
  notes?: string;
}

export interface UpdateStatusPayload {
  status: AppointmentStatus;
  doctorNotes?: string;
}
