import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Pencil, Trash2, ToggleLeft, ToggleRight } from "lucide-react";
import { deleteSchedule, toggleSchedule } from "@/features/doctor/api/schedule.api";
import { DAY_NAMES } from "@/core/constants/app.constants";
import { formatTime } from "@/core/utils/date.utils";
import { LoadingSpinner } from "@/shared/components/ui/LoadingSpinner";
import type { WorkingSchedule } from "@/shared/types/schedule.types";

interface ScheduleTableProps {
  schedules: WorkingSchedule[];
  loading?: boolean;
  onEdit: (schedule: WorkingSchedule) => void;
}

export function ScheduleTable({ schedules, loading = false, onEdit }: ScheduleTableProps) {
  const queryClient = useQueryClient();
  const [deletingId, setDeletingId] = useState<string | null>(null);

  const toggleMutation = useMutation({
    mutationFn: toggleSchedule,
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["schedules"] }),
  });

  const deleteMutation = useMutation({
    mutationFn: deleteSchedule,
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["schedules"] }),
    onSettled: () => setDeletingId(null),
  });

  const handleDelete = (id: string) => {
    if (!window.confirm("Bạn có chắc muốn xóa lịch làm việc này?")) return;
    setDeletingId(id);
    deleteMutation.mutate(id);
  };

  const sorted = [...schedules].sort((a, b) => a.dayOfWeek - b.dayOfWeek);

  return (
    <div className="overflow-x-auto">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b border-border bg-gray-50">
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Ngày</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Giờ bắt đầu</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Giờ kết thúc</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Slot (phút)</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Tối đa / slot</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Trạng thái</th>
            <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">Thao tác</th>
          </tr>
        </thead>
        <tbody>
          {loading ? (
            <tr>
              <td colSpan={7} className="py-12">
                <LoadingSpinner />
              </td>
            </tr>
          ) : sorted.length === 0 ? (
            <tr>
              <td colSpan={7} className="py-12 text-center text-text-secondary">
                Chưa có lịch làm việc nào
              </td>
            </tr>
          ) : (
            sorted.map((s) => (
              <tr key={s.id} className="border-b border-border hover:bg-gray-50 transition-colors">
                <td className="px-4 py-3 font-medium text-text-primary">
                  {DAY_NAMES[s.dayOfWeek]}
                </td>
                <td className="px-4 py-3 text-text-primary">{formatTime(s.startTime)}</td>
                <td className="px-4 py-3 text-text-primary">{formatTime(s.endTime)}</td>
                <td className="px-4 py-3 text-text-secondary">{s.slotDuration} phút</td>
                <td className="px-4 py-3 text-text-secondary">{s.maxPatientsPerSlot} BN</td>
                <td className="px-4 py-3">
                  <button
                    onClick={() => toggleMutation.mutate(s.id)}
                    disabled={toggleMutation.isPending}
                    className="flex items-center gap-1.5 text-sm transition-colors"
                  >
                    {s.isActive ? (
                      <>
                        <ToggleRight className="h-5 w-5 text-secondary" />
                        <span className="text-secondary font-medium">Hoạt động</span>
                      </>
                    ) : (
                      <>
                        <ToggleLeft className="h-5 w-5 text-gray-400" />
                        <span className="text-gray-400">Tắt</span>
                      </>
                    )}
                  </button>
                </td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-2">
                    <button
                      onClick={() => onEdit(s)}
                      className="p-1.5 text-text-secondary hover:text-primary hover:bg-blue-50 rounded-md transition-colors"
                      title="Chỉnh sửa"
                    >
                      <Pencil className="h-4 w-4" />
                    </button>
                    <button
                      onClick={() => handleDelete(s.id)}
                      disabled={deletingId === s.id}
                      className="p-1.5 text-text-secondary hover:text-red-600 hover:bg-red-50 rounded-md transition-colors"
                      title="Xóa"
                    >
                      {deletingId === s.id ? (
                        <LoadingSpinner size="sm" />
                      ) : (
                        <Trash2 className="h-4 w-4" />
                      )}
                    </button>
                  </div>
                </td>
              </tr>
            ))
          )}
        </tbody>
      </table>
    </div>
  );
}
