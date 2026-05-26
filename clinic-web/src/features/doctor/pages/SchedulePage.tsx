import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Plus } from "lucide-react";
import { getSchedules } from "@/features/doctor/api/schedule.api";
import { ScheduleTable } from "@/features/doctor/components/ScheduleTable";
import { ScheduleFormModal } from "@/features/doctor/components/ScheduleFormModal";
import { Button } from "@/shared/components/ui/Button";
import type { WorkingSchedule } from "@/shared/types/schedule.types";

export function SchedulePage() {
  const [showModal, setShowModal] = useState(false);
  const [editingSchedule, setEditingSchedule] = useState<WorkingSchedule | null>(null);

  const { data: schedules = [], isPending } = useQuery({
    queryKey: ["schedules"],
    queryFn: getSchedules,
  });

  const handleEdit = (schedule: WorkingSchedule) => {
    setEditingSchedule(schedule);
    setShowModal(true);
  };

  const handleClose = () => {
    setShowModal(false);
    setEditingSchedule(null);
  };

  return (
    <div className="space-y-5">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-text-primary">Lịch làm việc</h2>
          <p className="text-sm text-text-secondary mt-0.5">
            {schedules.length} ca làm việc
          </p>
        </div>
        <Button onClick={() => setShowModal(true)}>
          <Plus className="h-4 w-4" />
          Thêm lịch
        </Button>
      </div>

      <div className="bg-surface rounded-lg border border-border overflow-hidden">
        <ScheduleTable
          schedules={schedules}
          loading={isPending}
          onEdit={handleEdit}
        />
      </div>

      <ScheduleFormModal
        isOpen={showModal}
        onClose={handleClose}
        editingSchedule={editingSchedule}
      />
    </div>
  );
}
