import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { getDoctorAppointments } from "@/features/doctor/api/appointments.api";
import { StatusUpdateModal } from "@/features/doctor/components/StatusUpdateModal";
import { PrescriptionModal } from "@/features/doctor/components/PrescriptionModal";
import { Table } from "@/shared/components/ui/Table";
import { StatusBadge } from "@/shared/components/ui/Badge";
import { Pagination } from "@/shared/components/ui/Pagination";
import { usePagination } from "@/core/hooks/usePagination";
import { todayStr, formatDate, formatTime } from "@/core/utils/date.utils";
import { STATUS_LABELS, VALID_TRANSITIONS } from "@/core/constants/app.constants";
import type { Appointment, AppointmentStatus } from "@/shared/types/appointment.types";
import type { Column } from "@/shared/components/ui/Table";

const STATUS_OPTIONS: Array<{ value: AppointmentStatus | ""; label: string }> = [
  { value: "", label: "Tất cả trạng thái" },
  ...Object.entries(STATUS_LABELS).map(([value, label]) => ({
    value: value as AppointmentStatus,
    label,
  })),
];

export function AppointmentsPage() {
  const [dateFilter, setDateFilter] = useState(todayStr());
  const [statusFilter, setStatusFilter] = useState<AppointmentStatus | "">("");
  const [selected, setSelected] = useState<Appointment | null>(null);
  const [prescriptionTarget, setPrescriptionTarget] = useState<Appointment | null>(null);
  const { page, limit, goToPage, reset } = usePagination();

  const { data, isPending } = useQuery({
    queryKey: ["doctor-appointments", { date: dateFilter, status: statusFilter, page, limit }],
    queryFn: () =>
      getDoctorAppointments({
        date: dateFilter || undefined,
        status: statusFilter || undefined,
        page,
        limit,
      }),
  });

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
      key: "datetime",
      header: "Ngày giờ",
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
      key: "notes",
      header: "Ghi chú bệnh nhân",
      render: (a) => (
        <span className="text-text-secondary text-sm">{a.notes ?? "—"}</span>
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
        const canPrescribe = ["IN_PROGRESS", "COMPLETED"].includes(a.status);
        return (
          <div className="flex items-center gap-3">
            {canUpdate && (
              <button
                onClick={() => setSelected(a)}
                className="text-sm text-primary hover:underline font-medium"
              >
                Cập nhật
              </button>
            )}
            {canPrescribe && (
              <button
                onClick={() => setPrescriptionTarget(a)}
                className="text-sm text-green-600 hover:underline font-medium"
              >
                Đơn thuốc
              </button>
            )}
            {!canUpdate && !canPrescribe && (
              <span className="text-xs text-text-secondary">—</span>
            )}
          </div>
        );
      },
    },
  ];

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-bold text-text-primary">Lịch hẹn của tôi</h2>
        <p className="text-sm text-text-secondary mt-0.5">
          Tổng {data?.pagination.total ?? 0} lịch hẹn
        </p>
      </div>

      {/* Filters */}
      <div className="flex gap-3">
        <input
          type="date"
          value={dateFilter}
          onChange={(e) => {
            setDateFilter(e.target.value);
            reset();
          }}
          className="px-3 py-2 text-sm border border-border rounded-md focus:outline-none focus:ring-2 focus:ring-primary"
        />
        <select
          value={statusFilter}
          onChange={(e) => {
            setStatusFilter(e.target.value as AppointmentStatus | "");
            reset();
          }}
          className="px-3 py-2 text-sm border border-border rounded-md focus:outline-none focus:ring-2 focus:ring-primary bg-white"
        >
          {STATUS_OPTIONS.map((opt) => (
            <option key={opt.value} value={opt.value}>
              {opt.label}
            </option>
          ))}
        </select>
        <button
          onClick={() => {
            setDateFilter("");
            setStatusFilter("");
            reset();
          }}
          className="px-3 py-2 text-sm text-text-secondary hover:text-text-primary border border-border rounded-md hover:bg-gray-50 transition-colors"
        >
          Xóa bộ lọc
        </button>
      </div>

      {/* Table */}
      <div className="bg-surface rounded-lg border border-border overflow-hidden">
        <Table
          columns={columns}
          data={data?.data ?? []}
          keyExtractor={(a) => a.id}
          loading={isPending}
          emptyText="Không có lịch hẹn nào"
        />
        {data && (
          <Pagination
            page={page}
            totalPages={data.pagination.totalPages}
            onPageChange={goToPage}
            total={data.pagination.total}
            limit={limit}
          />
        )}
      </div>

      <StatusUpdateModal
        isOpen={!!selected}
        onClose={() => setSelected(null)}
        appointment={selected}
      />

      <PrescriptionModal
        isOpen={!!prescriptionTarget}
        onClose={() => setPrescriptionTarget(null)}
        appointment={prescriptionTarget}
      />
    </div>
  );
}
