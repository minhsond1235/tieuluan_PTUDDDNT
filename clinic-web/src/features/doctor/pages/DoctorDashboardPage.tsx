import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { CalendarDays, Clock, CheckCircle } from "lucide-react";
import { getDoctorAppointments } from "@/features/doctor/api/appointments.api";
import { StatusUpdateModal } from "@/features/doctor/components/StatusUpdateModal";
import { StatsCard } from "@/features/admin/components/StatsCard";
import { Table } from "@/shared/components/ui/Table";
import { StatusBadge } from "@/shared/components/ui/Badge";
import { useAuth } from "@/core/hooks/useAuth";
import { todayStr, formatTime } from "@/core/utils/date.utils";
import type { Appointment } from "@/shared/types/appointment.types";
import type { Column } from "@/shared/components/ui/Table";
import { VALID_TRANSITIONS } from "@/core/constants/app.constants";

export function DoctorDashboardPage() {
  const { user } = useAuth();
  const [selected, setSelected] = useState<Appointment | null>(null);
  const today = todayStr();

  const { data: todayData, isPending: todayLoading } = useQuery({
    queryKey: ["doctor-appointments", { date: today }],
    queryFn: () => getDoctorAppointments({ date: today, limit: 50 }),
  });

  const { data: weekData, isPending: weekLoading } = useQuery({
    queryKey: ["doctor-appointments-week"],
    queryFn: () => getDoctorAppointments({ limit: 100 }),
  });

  const appointments = todayData?.data ?? [];
  const pending = appointments.filter((a) => a.status === "PENDING").length;
  const completed = (weekData?.data ?? []).filter((a) => a.status === "COMPLETED").length;

  const columns: Column<Appointment>[] = [
    {
      key: "patient",
      header: "Bệnh nhân",
      render: (a) => (
        <div>
          <p className="font-medium">{a.patient.name}</p>
          <p className="text-xs text-text-secondary">{a.patient.phone}</p>
        </div>
      ),
    },
    {
      key: "time",
      header: "Thời gian",
      render: (a) => (
        <span>
          {formatTime(a.startTime)} – {formatTime(a.endTime)}
        </span>
      ),
    },
    {
      key: "notes",
      header: "Ghi chú",
      render: (a) => (
        <span className="text-text-secondary">{a.notes ?? "—"}</span>
      ),
    },
    {
      key: "status",
      header: "Trạng thái",
      render: (a) => <StatusBadge status={a.status} />,
    },
    {
      key: "actions",
      header: "Thao tác",
      render: (a) => {
        const canUpdate = (VALID_TRANSITIONS[a.status] ?? []).length > 0;
        if (!canUpdate) return <span className="text-text-secondary text-xs">—</span>;
        return (
          <button
            onClick={() => setSelected(a)}
            className="text-sm text-primary hover:underline"
          >
            Cập nhật
          </button>
        );
      },
    },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-text-primary">
          Xin chào, BS. {user?.name}
        </h2>
        <p className="text-sm text-text-secondary mt-0.5">
          Hôm nay, {new Date().toLocaleDateString("vi-VN")}
        </p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-3 gap-4">
        <StatsCard
          title="Lịch hẹn hôm nay"
          value={todayData?.pagination.total ?? 0}
          icon={CalendarDays}
          color="blue"
          loading={todayLoading}
        />
        <StatsCard
          title="Đang chờ"
          value={pending}
          icon={Clock}
          color="yellow"
          loading={todayLoading}
        />
        <StatsCard
          title="Hoàn thành tuần này"
          value={completed}
          icon={CheckCircle}
          color="green"
          loading={weekLoading}
        />
      </div>

      {/* Today's appointments */}
      <div className="bg-surface rounded-lg border border-border overflow-hidden">
        <div className="px-5 py-4 border-b border-border">
          <h3 className="font-semibold text-text-primary">Lịch hẹn hôm nay</h3>
        </div>
        <Table
          columns={columns}
          data={appointments}
          keyExtractor={(a) => a.id}
          loading={todayLoading}
          emptyText="Không có lịch hẹn hôm nay"
        />
      </div>

      <StatusUpdateModal
        isOpen={!!selected}
        onClose={() => setSelected(null)}
        appointment={selected}
      />
    </div>
  );
}
