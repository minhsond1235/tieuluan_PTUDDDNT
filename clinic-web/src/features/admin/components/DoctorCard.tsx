import { Star, Briefcase, MapPin } from "lucide-react";
import type { Doctor } from "@/shared/types/doctor.types";
import { Avatar } from "@/shared/components/ui/Avatar";
import { formatCurrency, formatRating } from "@/core/utils/format.utils";

interface DoctorCardProps {
  doctor: Doctor;
}

export function DoctorCard({ doctor }: DoctorCardProps) {
  return (
    <div className="flex items-center gap-4 py-3 border-b border-border last:border-0">
      <Avatar src={doctor.user.avatar} name={doctor.user.name} size="md" />
      <div className="flex-1 min-w-0">
        <p className="text-sm font-semibold text-text-primary truncate">
          BS. {doctor.user.name}
        </p>
        <p className="text-xs text-text-secondary">{doctor.specialization}</p>
        <div className="flex items-center gap-3 mt-1">
          <span className="flex items-center gap-1 text-xs text-text-secondary">
            <Briefcase className="h-3 w-3" />
            {doctor.experienceYears} năm
          </span>
          <span className="flex items-center gap-1 text-xs text-yellow-600">
            <Star className="h-3 w-3 fill-yellow-400 text-yellow-400" />
            {formatRating(doctor.rating)}
          </span>
        </div>
      </div>
      <div className="text-right flex-shrink-0">
        <p className="text-sm font-medium text-primary">
          {formatCurrency(doctor.consultationFee)}
        </p>
        <span
          className={`text-xs font-medium ${doctor.isAvailable ? "text-secondary" : "text-gray-400"}`}
        >
          {doctor.isAvailable ? "Đang hoạt động" : "Tạm nghỉ"}
        </span>
      </div>
    </div>
  );
}

export function DoctorRow({ doctor }: DoctorCardProps) {
  return (
    <div className="flex items-center gap-4 px-4 py-3 border-b border-border last:border-0 hover:bg-gray-50">
      <Avatar src={doctor.user.avatar} name={doctor.user.name} size="sm" />
      <div className="flex-1 min-w-0">
        <p className="text-sm font-medium text-text-primary">BS. {doctor.user.name}</p>
        <p className="text-xs text-text-secondary">{doctor.specialization}</p>
      </div>
      <div className="flex items-center gap-2 text-xs text-text-secondary">
        <Briefcase className="h-3.5 w-3.5" />
        {doctor.experienceYears} năm KN
      </div>
      <div className="flex items-center gap-1 text-xs text-yellow-600">
        <Star className="h-3.5 w-3.5 fill-yellow-400 text-yellow-400" />
        {formatRating(doctor.rating)} ({doctor.reviewCount})
      </div>
      <p className="text-sm font-medium text-primary w-28 text-right">
        {formatCurrency(doctor.consultationFee)}
      </p>
      <div className="flex items-center gap-1 text-xs">
        <MapPin className="h-3.5 w-3.5 text-text-secondary" />
        <span
          className={doctor.isAvailable ? "text-secondary font-medium" : "text-gray-400"}
        >
          {doctor.isAvailable ? "Hoạt động" : "Tạm nghỉ"}
        </span>
      </div>
    </div>
  );
}
