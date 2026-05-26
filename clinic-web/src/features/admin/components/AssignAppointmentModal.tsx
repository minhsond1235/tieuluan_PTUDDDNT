import { useState, useEffect } from "react";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Modal } from "@/shared/components/ui/Modal";
import { Button } from "@/shared/components/ui/Button";
import { Input } from "@/shared/components/ui/Input";
import { getDoctors, getDoctorSlots } from "@/features/admin/api/doctors.api";
import { assignAppointment } from "@/features/admin/api/appointments.api";
import { todayStr, formatTime } from "@/core/utils/date.utils";

const schema = z.object({
  patientId: z.string().min(1, "Vui lòng nhập ID bệnh nhân"),
  doctorId: z.string().min(1, "Vui lòng chọn bác sĩ"),
  appointmentDate: z.string().min(1, "Vui lòng chọn ngày"),
  startTime: z.string().min(1, "Vui lòng chọn giờ"),
  notes: z.string().optional(),
});

type FormData = z.infer<typeof schema>;

interface AssignAppointmentModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export function AssignAppointmentModal({
  isOpen,
  onClose,
}: AssignAppointmentModalProps) {
  const queryClient = useQueryClient();
  const [selectedDoctorId, setSelectedDoctorId] = useState("");
  const [selectedDate, setSelectedDate] = useState(todayStr());

  const {
    register,
    handleSubmit,
    watch,
    reset,
    setValue,
    formState: { errors },
  } = useForm<FormData>({
    resolver: zodResolver(schema),
    defaultValues: { appointmentDate: todayStr() },
  });

  const watchDoctorId = watch("doctorId");
  const watchDate = watch("appointmentDate");

  useEffect(() => {
    setSelectedDoctorId(watchDoctorId ?? "");
  }, [watchDoctorId]);

  useEffect(() => {
    setSelectedDate(watchDate ?? todayStr());
    setValue("startTime", "");
  }, [watchDate, setValue]);

  const { data: doctorsData } = useQuery({
    queryKey: ["doctors-all"],
    queryFn: () => getDoctors({ limit: 100 }),
    enabled: isOpen,
  });

  const { data: slots, isPending: slotsLoading } = useQuery({
    queryKey: ["doctor-slots", selectedDoctorId, selectedDate],
    queryFn: () => getDoctorSlots(selectedDoctorId, selectedDate),
    enabled: !!selectedDoctorId && !!selectedDate,
  });

  const mutation = useMutation({
    mutationFn: (data: FormData) => {
      const slot = slots?.find((s) => s.startTime === data.startTime);
      return assignAppointment({
        patientId: data.patientId,
        doctorId: data.doctorId,
        appointmentDate: data.appointmentDate,
        startTime: data.startTime,
        endTime: slot?.endTime ?? data.startTime,
        notes: data.notes,
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["admin-appointments"] });
      reset();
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
      title="Gán lịch hẹn"
      size="lg"
      footer={
        <div className="flex justify-end gap-2">
          <Button variant="outline" onClick={handleClose}>
            Hủy
          </Button>
          <Button
            loading={mutation.isPending}
            onClick={handleSubmit((d) => mutation.mutate(d))}
          >
            Xác nhận
          </Button>
        </div>
      }
    >
      <form className="space-y-4">
        <Input
          id="patientId"
          label="ID Bệnh nhân"
          placeholder="Nhập ID bệnh nhân"
          error={errors.patientId?.message}
          {...register("patientId")}
        />

        <div className="flex flex-col gap-1">
          <label className="text-sm font-medium text-text-primary">Bác sĩ</label>
          <select
            className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm text-text-primary focus:outline-none focus:ring-2 focus:ring-primary"
            {...register("doctorId")}
          >
            <option value="">-- Chọn bác sĩ --</option>
            {doctorsData?.data.map((d) => (
              <option key={d.id} value={d.id}>
                BS. {d.user.name} — {d.specialization}
              </option>
            ))}
          </select>
          {errors.doctorId && (
            <p className="text-xs text-red-600">{errors.doctorId.message}</p>
          )}
        </div>

        <Input
          id="appointmentDate"
          label="Ngày khám"
          type="date"
          min={todayStr()}
          error={errors.appointmentDate?.message}
          {...register("appointmentDate")}
        />

        <div className="flex flex-col gap-1">
          <label className="text-sm font-medium text-text-primary">Khung giờ</label>
          {slotsLoading ? (
            <p className="text-sm text-text-secondary">Đang tải khung giờ...</p>
          ) : (
            <select
              className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm text-text-primary focus:outline-none focus:ring-2 focus:ring-primary"
              {...register("startTime")}
              disabled={!selectedDoctorId}
            >
              <option value="">-- Chọn khung giờ --</option>
              {slots
                ?.filter((s) => s.isAvailable)
                .map((s) => (
                  <option key={s.startTime} value={s.startTime}>
                    {formatTime(s.startTime)} – {formatTime(s.endTime)}
                  </option>
                ))}
            </select>
          )}
          {errors.startTime && (
            <p className="text-xs text-red-600">{errors.startTime.message}</p>
          )}
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor="notes" className="text-sm font-medium text-text-primary">
            Ghi chú (tùy chọn)
          </label>
          <textarea
            id="notes"
            rows={3}
            placeholder="Lý do khám, triệu chứng..."
            className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm text-text-primary placeholder-text-secondary focus:outline-none focus:ring-2 focus:ring-primary resize-none"
            {...register("notes")}
          />
        </div>

        {mutation.isError && (
          <p className="text-sm text-red-600">
            Không thể tạo lịch hẹn. Vui lòng thử lại.
          </p>
        )}
      </form>
    </Modal>
  );
}
