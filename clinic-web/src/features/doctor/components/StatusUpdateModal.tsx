import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Modal } from "@/shared/components/ui/Modal";
import { Button } from "@/shared/components/ui/Button";
import { StatusBadge } from "@/shared/components/ui/Badge";
import { updateAppointmentStatus } from "@/features/doctor/api/appointments.api";
import {
  STATUS_LABELS,
  VALID_TRANSITIONS,
} from "@/core/constants/app.constants";
import type { Appointment, AppointmentStatus } from "@/shared/types/appointment.types";

interface StatusUpdateModalProps {
  isOpen: boolean;
  onClose: () => void;
  appointment: Appointment | null;
}

export function StatusUpdateModal({
  isOpen,
  onClose,
  appointment,
}: StatusUpdateModalProps) {
  const queryClient = useQueryClient();
  const [newStatus, setNewStatus] = useState<AppointmentStatus | "">("");
  const [doctorNotes, setDoctorNotes] = useState("");

  const validNext = appointment
    ? VALID_TRANSITIONS[appointment.status] ?? []
    : [];

  const mutation = useMutation({
    mutationFn: () => {
      if (!appointment || !newStatus) throw new Error("Thiếu thông tin");
      return updateAppointmentStatus(appointment.id, {
        status: newStatus as AppointmentStatus,
        doctorNotes: doctorNotes || undefined,
      });
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["doctor-appointments"] });
      handleClose();
    },
  });

  const handleClose = () => {
    setNewStatus("");
    setDoctorNotes("");
    onClose();
  };

  if (!appointment) return null;

  return (
    <Modal
      isOpen={isOpen}
      onClose={handleClose}
      title="Cập nhật trạng thái lịch hẹn"
      footer={
        <div className="flex justify-end gap-2">
          <Button variant="outline" onClick={handleClose}>
            Hủy
          </Button>
          <Button
            loading={mutation.isPending}
            disabled={!newStatus}
            onClick={() => mutation.mutate()}
          >
            Xác nhận
          </Button>
        </div>
      }
    >
      <div className="space-y-4">
        {/* Patient info */}
        <div className="p-3 bg-gray-50 rounded-md space-y-1">
          <p className="text-sm font-medium text-text-primary">
            {appointment.patient.name}
          </p>
          <p className="text-xs text-text-secondary">{appointment.patient.phone}</p>
          <div className="flex items-center gap-2 mt-2">
            <span className="text-xs text-text-secondary">Trạng thái hiện tại:</span>
            <StatusBadge status={appointment.status} />
          </div>
        </div>

        {/* New status */}
        <div className="flex flex-col gap-1">
          <label className="text-sm font-medium text-text-primary">
            Trạng thái mới
          </label>
          {validNext.length === 0 ? (
            <p className="text-sm text-text-secondary italic">
              Không có trạng thái tiếp theo hợp lệ
            </p>
          ) : (
            <select
              value={newStatus}
              onChange={(e) => setNewStatus(e.target.value as AppointmentStatus)}
              className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary"
            >
              <option value="">-- Chọn trạng thái --</option>
              {validNext.map((s) => (
                <option key={s} value={s}>
                  {STATUS_LABELS[s]}
                </option>
              ))}
            </select>
          )}
        </div>

        {/* Doctor notes */}
        <div className="flex flex-col gap-1">
          <label htmlFor="doctorNotes" className="text-sm font-medium text-text-primary">
            Ghi chú bác sĩ (tùy chọn)
          </label>
          <textarea
            id="doctorNotes"
            rows={4}
            value={doctorNotes}
            onChange={(e) => setDoctorNotes(e.target.value)}
            placeholder="Kết quả khám, chẩn đoán, đơn thuốc..."
            className="w-full rounded-md border border-border bg-white px-3 py-2 text-sm placeholder-text-secondary focus:outline-none focus:ring-2 focus:ring-primary resize-none"
          />
        </div>

        {mutation.isError && (
          <p className="text-sm text-red-600">
            Không thể cập nhật trạng thái. Vui lòng thử lại.
          </p>
        )}
      </div>
    </Modal>
  );
}
