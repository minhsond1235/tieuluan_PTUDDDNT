import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus } from "lucide-react";
import { getAdminAppointments } from "@/features/admin/api/appointments.api";
import { AppointmentTable } from "@/features/admin/components/AppointmentTable";
import { AssignAppointmentModal } from "@/features/admin/components/AssignAppointmentModal";
import { Pagination } from "@/shared/components/ui/Pagination";
import { Button } from "@/shared/components/ui/Button";
import { usePagination } from "@/core/hooks/usePagination";
import { todayStr } from "@/core/utils/date.utils";
import type { AppointmentStatus } from "@/shared/types/appointment.types";
import { STATUS_LABELS } from "@/core/constants/app.constants";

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
  const [showModal, setShowModal] = useState(false);
  const { page, limit, goToPage, reset } = usePagination();

  const { data, isPending } = useQuery({
    queryKey: ["admin-appointments", { date: dateFilter, status: statusFilter, page, limit }],
    queryFn: () =>
      getAdminAppointments({
        date: dateFilter || undefined,
        status: statusFilter || undefined,
        page,
        limit,
      }),
  });

  const handleFilterChange = () => reset();

  return (
    <div className="space-y-5">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-text-primary">Quản lý lịch hẹn</h2>
          <p className="text-sm text-text-secondary mt-0.5">
            Tổng {data?.pagination.total ?? 0} lịch hẹn
          </p>
        </div>
        <Button onClick={() => setShowModal(true)}>
          <Plus className="h-4 w-4" />
          Gán bác sĩ
        </Button>
      </div>

      {/* Filters */}
      <div className="flex gap-3">
        <input
          type="date"
          value={dateFilter}
          onChange={(e) => {
            setDateFilter(e.target.value);
            handleFilterChange();
          }}
          className="px-3 py-2 text-sm border border-border rounded-md focus:outline-none focus:ring-2 focus:ring-primary"
        />
        <select
          value={statusFilter}
          onChange={(e) => {
            setStatusFilter(e.target.value as AppointmentStatus | "");
            handleFilterChange();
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
        <AppointmentTable
          appointments={data?.data ?? []}
          loading={isPending}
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

      <AssignAppointmentModal
        isOpen={showModal}
        onClose={() => setShowModal(false)}
      />
    </div>
  );
}
