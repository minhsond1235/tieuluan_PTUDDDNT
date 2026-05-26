export interface Doctor {
  id: string;
  userId: string;
  specialization: string;
  bio: string;
  experienceYears: number;
  consultationFee: number;
  clinicAddress: string;
  rating: number;
  reviewCount: number;
  isAvailable: boolean;
  user: {
    name: string;
    avatar: string | null;
  };
}

export interface DoctorSlot {
  startTime: string;
  endTime: string;
  isAvailable: boolean;
}

export interface DoctorsListParams {
  page?: number;
  limit?: number;
  specialization?: string;
  search?: string;
}
