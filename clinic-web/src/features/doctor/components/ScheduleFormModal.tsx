import { useEffect } from "react";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Modal } from "@/shared/components/ui/Modal";
import { Button } from "@/shared/components/ui/Button";
import { Input } from "@/shared/components/ui/Input";
import { createSchedule, updateSchedule } from "@/features/doctor/api/schedule.api";
import { DAY_NAMES } from "@/core/constants/app.constants";
import type { WorkingSchedule } from "@/shared/types/schedule.types";

const schema = z
  .object({
    dayOfWeek: z.coerce.number().min(0).max(6),
    startTime: z.string().min(1, "Vui lòng chọn giờ bắt đầu"),
    endTime: z.string().min(1, "Vui lòng chọn giờ kết thúc"),
    slotDuration: z.coerce.number().min(15, "Tối thiểu 15 phút").max(120),
    maxPatientsPerSlot: z.coerce.number().min(1).max(10),
  })
  .refine((d) => d.startTime < d.endTime, {
    message: "Giờ kết thúc phải sau giờ bắt đầu",
    path: ["endTime"],
  });

type FormData = z.infer<typeof schema>;

interface ScheduleFormModalProps {
  isOpen: boolean;
  onClose: () => void;
  editingSchedule?: WorkingSchedule | null;
}

export function ScheduleFormModal({
  isOpen,
  onClose,
  editingSchedule,
}: ScheduleFormModalProps) {
  const queryClient = useQueryClient();

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm<FormData>({
    resolver: zodResolver(schema),
    defaultValues: {
      dayOfWeek: 1,
      slotDuration: 30,
      maxPatientsPerSlot: 1,
    },
  });

  useEffect(() => {
    if (editingSchedule) {
      reset({
        dayOfWeek: editingSchedule.dayOfWeek,
        startTime: editingSchedule.startTime.substring(0, 5),
        endTime: editingSchedule.endTime.substring(0, 5),
        slotDuration: editingSchedule.slotDuration,
        maxPatientsPerSlot: editingSchedule.maxPatientsPerSlot,
      });
    } else {
      reset({ dayOfWeek: 1, slotDuration: 30, maxPatientsPerSlot: 1 });
    }
  }, [editingSchedule, reset, isOpen]);

  const mutation = useMutation({
    mutationFn: (data: FormData) =>
      editingSchedule
        ? updateSchedule(editingSchedule.id, data)
        : createSchedule(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["schedules"] });
      onClose();
    },
  });

  const handleClose = () => {
    reset();
    onClose();
  };

  return (
    <Modal
      isOpen={isOpen}
      onClose={handleClose}
      title={editingSchedule ? "Chỉnh sửa lịch làm việc" : "Thêm lịch làm việc"}
      footer={
        <div className="flex justify-end gap-2">
          <Button variant="outline" onClick={handleClose}>
            Hủy
          </Button>
          <Button
            loading={mutation.isPending}
            onClick={handleSubmit((d) => mutation.mutate(d))}
          >
            {editingSchedule ? "Cập nhật" : "Thêm lịch"}
          </Button>
        </div>
      }
    >
      <form className="space-y-4">
        <div className="flex flex-col gap-1">
          <label className="text-sm font-medium text-text-primary">Ngày trong tuần</label>
          <select
            className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary"
            {...register("dayOfWeek")}
          >
            {DAY_NAMES.map((name, i) => (
              <option key={i} value={i}>
                {name}
              </option>
            ))}
          </select>
          {errors.dayOfWeek && (
            <p className="text-xs text-red-600">{errors.dayOfWeek.message}</p>
          )}
        </div>

        <div className="grid grid-cols-2 gap-3">
          <Input
            id="startTime"
            label="Giờ bắt đầu"
            type="time"
            error={errors.startTime?.message}
            {...register("startTime")}
          />
          <Input
            id="endTime"
            label="Giờ kết thúc"
            type="time"
            error={errors.endTime?.message}
            {...register("endTime")}
          />
        </div>

        <div className="grid grid-cols-2 gap-3">
          <Input
            id="slotDuration"
            label="Thời lượng slot (phút)"
            type="number"
            min={15}
            max={120}
            step={15}
            error={errors.slotDuration?.message}
            {...register("slotDuration")}
          />
          <Input
            id="maxPatientsPerSlot"
            label="Số bệnh nhân / slot"
            type="number"
            min={1}
            max={10}
            error={errors.maxPatientsPerSlot?.message}
            {...register("maxPatientsPerSlot")}
          />
        </div>

        {mutation.isError && (
          <p className="text-sm text-red-600">
            Không thể lưu lịch làm việc. Vui lòng thử lại.
          </p>
        )}
      </form>
    </Modal>
  );
}
