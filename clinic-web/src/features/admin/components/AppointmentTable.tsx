import type { Appointment } from "@/shared/types/appointment.types";
import { Table } from "@/shared/components/ui/Table";
import { StatusBadge } from "@/shared/components/ui/Badge";
import { formatDate, formatTime } from "@/core/utils/date.utils";
import type { Column } from "@/shared/components/ui/Table";

interface AppointmentTableProps {
  appointments: Appointment[];
  loading?: boolean;
  limit?: number;
}

export function AppointmentTable({
  appointments,
  loading = false,
  limit,
}: AppointmentTableProps) {
  const data = limit ? appointments.slice(0, limit) : appointments;

  const columns: Column<Appointment>[] = [
    {
      key: "patient",
      header: "Bệnh nhân",
      render: (a) => (
        <div>
          <p className="font-medium text-text-primary">{a.patient.name}</p>
          <p className="text-xs text-text-secondary">{a.patient.phone}</p>
        </div>
      ),
    },
    {
      key: "doctor",
      header: "Bác sĩ",
      render: (a) => (
        <span className="text-text-primary">BS. {a.doctor.user.name}</span>
      ),
    },
    {
      key: "appointmentDate",
      header: "Ngày khám",
      render: (a) => (
        <div>
          <p>{formatDate(a.appointmentDate)}</p>
          <p className="text-xs text-text-secondary">
            {formatTime(a.startTime)} – {formatTime(a.endTime)}
          </p>
        </div>
      ),
    },
    {
      key: "status",
      header: "Trạng thái",
      render: (a) => <StatusBadge status={a.status} />,
    },
    {
      key: "notes",
      header: "Ghi chú",
      render: (a) => (
        <span className="text-text-secondary text-sm truncate max-w-[200px] block">
          {a.notes ?? "—"}
        </span>
      ),
    },
  ];

  return (
    <Table
      columns={columns}
      data={data}
      keyExtractor={(a) => a.id}
      loading={loading}
      emptyText="Không có lịch hẹn nào"
    />
  );
}
