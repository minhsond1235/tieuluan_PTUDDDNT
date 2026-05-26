import { Phone, Clock, RefreshCw } from "lucide-react";
import { StatusBadge } from "@/shared/components/ui/Badge";
import { formatTime } from "@/core/utils/date.utils";
import type { Appointment } from "@/shared/types/appointment.types";
import { VALID_TRANSITIONS } from "@/core/constants/app.constants";

interface AppointmentCardProps {
  appointment: Appointment;
  onUpdateStatus: (appointment: Appointment) => void;
}

export function AppointmentCard({ appointment, onUpdateStatus }: AppointmentCardProps) {
  const canUpdate = (VALID_TRANSITIONS[appointment.status] ?? []).length > 0;

  return (
    <div className="bg-surface border border-border rounded-lg p-4 space-y-3">
      <div className="flex items-start justify-between">
        <div>
          <p className="font-semibold text-text-primary">{appointment.patient.name}</p>
          <div className="flex items-center gap-1 mt-0.5 text-sm text-text-secondary">
            <Phone className="h-3.5 w-3.5" />
            {appointment.patient.phone}
          </div>
        </div>
        <StatusBadge status={appointment.status} />
      </div>

      <div className="flex items-center gap-1.5 text-sm text-text-secondary">
        <Clock className="h-3.5 w-3.5" />
        {formatTime(appointment.startTime)} – {formatTime(appointment.endTime)}
      </div>

      {appointment.notes && (
        <p className="text-sm text-text-secondary bg-gray-50 rounded px-3 py-2">
          {appointment.notes}
        </p>
      )}

      {canUpdate && (
        <button
          onClick={() => onUpdateStatus(appointment)}
          className="flex items-center gap-1.5 text-sm text-primary hover:underline"
        >
          <RefreshCw className="h-3.5 w-3.5" />
          Cập nhật trạng thái
        </button>
      )}
    </div>
  );
}
