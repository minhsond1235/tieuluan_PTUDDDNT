import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Plus, Trash2, Pill } from "lucide-react";
import { Modal } from "@/shared/components/ui/Modal";
import { Button } from "@/shared/components/ui/Button";
import {
  createPrescription,
  getPrescriptionByAppointment,
  type PrescriptionItem,
} from "@/features/doctor/api/prescriptions.api";
import type { Appointment } from "@/shared/types/appointment.types";

interface PrescriptionModalProps {
  isOpen: boolean;
  onClose: () => void;
  appointment: Appointment | null;
}

const emptyItem = (): PrescriptionItem => ({
  medicineName: "",
  dosage: "",
  frequency: "",
  duration: "",
  instructions: "",
  quantity: "",
});

export function PrescriptionModal({ isOpen, onClose, appointment }: PrescriptionModalProps) {
  const queryClient = useQueryClient();
  const [diagnosis, setDiagnosis] = useState("");
  const [notes, setNotes] = useState("");
  const [items, setItems] = useState<PrescriptionItem[]>([emptyItem()]);

  // Check if prescription already exists
  const { data: existing, isPending: loadingExisting } = useQuery({
    queryKey: ["prescription-appointment", appointment?.id],
    queryFn: () => getPrescriptionByAppointment(appointment!.id),
    enabled: isOpen && !!appointment,
  });

  const mutation = useMutation({
    mutationFn: () =>
      createPrescription({
        appointmentId: appointment!.id,
        diagnosis: diagnosis || undefined,
        notes: notes || undefined,
        items,
      }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["prescription-appointment", appointment?.id] });
      queryClient.invalidateQueries({ queryKey: ["doctor-appointments"] });
      handleClose();
    },
  });

  const handleClose = () => {
    setDiagnosis("");
    setNotes("");
    setItems([emptyItem()]);
    onClose();
  };

  const updateItem = (index: number, field: keyof PrescriptionItem, value: string) => {
    setItems((prev) => prev.map((item, i) => (i === index ? { ...item, [field]: value } : item)));
  };

  const addItem = () => setItems((prev) => [...prev, emptyItem()]);

  const removeItem = (index: number) =>
    setItems((prev) => prev.filter((_, i) => i !== index));

  const isValid = items.every(
    (it) => it.medicineName.trim() && it.dosage.trim() && it.frequency.trim() && it.duration.trim()
  );

  if (!appointment) return null;

  return (
    <Modal
      isOpen={isOpen}
      onClose={handleClose}
      title="Kê đơn thuốc"
      size="xl"
      footer={
        !existing ? (
          <div className="flex justify-end gap-2">
            <Button variant="outline" onClick={handleClose}>
              Hủy
            </Button>
            <Button
              loading={mutation.isPending}
              disabled={!isValid || loadingExisting}
              onClick={() => mutation.mutate()}
            >
              Lưu đơn thuốc
            </Button>
          </div>
        ) : undefined
      }
    >
      {loadingExisting ? (
        <div className="flex justify-center py-8 text-text-secondary text-sm">Đang tải...</div>
      ) : existing ? (
        // View existing prescription
        <div className="space-y-4">
          <div className="p-3 bg-blue-50 border border-blue-200 rounded-md text-sm text-blue-700 font-medium">
            Đơn thuốc đã được kê cho lịch hẹn này
          </div>

          {existing.diagnosis && (
            <div>
              <p className="text-xs font-semibold text-text-secondary uppercase tracking-wide mb-1">Chẩn đoán</p>
              <p className="text-sm text-text-primary">{existing.diagnosis}</p>
            </div>
          )}

          <div>
            <p className="text-xs font-semibold text-text-secondary uppercase tracking-wide mb-2">
              Thuốc ({existing.items.length})
            </p>
            <div className="space-y-2">
              {existing.items.map((item, i) => (
                <div key={i} className="p-3 bg-gray-50 rounded-md border border-border">
                  <div className="flex items-center gap-2 mb-1">
                    <Pill className="w-4 h-4 text-primary" />
                    <span className="font-medium text-sm text-text-primary">{item.medicineName}</span>
                    {item.quantity && (
                      <span className="ml-auto text-xs text-text-secondary">SL: {item.quantity}</span>
                    )}
                  </div>
                  <div className="text-xs text-text-secondary space-y-0.5 ml-6">
                    <p>Liều: {item.dosage} · {item.frequency} · {item.duration}</p>
                    {item.instructions && <p>Hướng dẫn: {item.instructions}</p>}
                  </div>
                </div>
              ))}
            </div>
          </div>

          {existing.notes && (
            <div>
              <p className="text-xs font-semibold text-text-secondary uppercase tracking-wide mb-1">Ghi chú</p>
              <p className="text-sm text-text-primary">{existing.notes}</p>
            </div>
          )}
        </div>
      ) : (
        // Create new prescription form
        <div className="space-y-5">
          {/* Patient info */}
          <div className="p-3 bg-gray-50 rounded-md">
            <p className="text-sm font-medium text-text-primary">{appointment.patient.name}</p>
            <p className="text-xs text-text-secondary">{appointment.patient.phone}</p>
          </div>

          {/* Diagnosis */}
          <div className="flex flex-col gap-1">
            <label className="text-sm font-medium text-text-primary">Chẩn đoán</label>
            <input
              type="text"
              value={diagnosis}
              onChange={(e) => setDiagnosis(e.target.value)}
              placeholder="VD: Viêm họng cấp, cao huyết áp..."
              className="w-full rounded-md border border-border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary"
            />
          </div>

          {/* Medicine items */}
          <div>
            <div className="flex items-center justify-between mb-2">
              <label className="text-sm font-medium text-text-primary">
                Danh sách thuốc <span className="text-red-500">*</span>
              </label>
              <button
                type="button"
                onClick={addItem}
                className="flex items-center gap-1 text-xs text-primary hover:underline"
              >
                <Plus className="w-3.5 h-3.5" /> Thêm thuốc
              </button>
            </div>

            <div className="space-y-3">
              {items.map((item, index) => (
                <div key={index} className="p-3 border border-border rounded-md space-y-2 bg-gray-50/50">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-semibold text-text-secondary">Thuốc #{index + 1}</span>
                    {items.length > 1 && (
                      <button
                        type="button"
                        onClick={() => removeItem(index)}
                        className="text-red-400 hover:text-red-600"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </button>
                    )}
                  </div>

                  <div className="grid grid-cols-2 gap-2">
                    <div className="col-span-2">
                      <input
                        type="text"
                        value={item.medicineName}
                        onChange={(e) => updateItem(index, "medicineName", e.target.value)}
                        placeholder="Tên thuốc *"
                        className="w-full rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                      />
                    </div>
                    <input
                      type="text"
                      value={item.dosage}
                      onChange={(e) => updateItem(index, "dosage", e.target.value)}
                      placeholder="Liều dùng * (VD: 500mg)"
                      className="rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                    />
                    <input
                      type="text"
                      value={item.frequency}
                      onChange={(e) => updateItem(index, "frequency", e.target.value)}
                      placeholder="Tần suất * (VD: 2 lần/ngày)"
                      className="rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                    />
                    <input
                      type="text"
                      value={item.duration}
                      onChange={(e) => updateItem(index, "duration", e.target.value)}
                      placeholder="Thời gian * (VD: 7 ngày)"
                      className="rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                    />
                    <input
                      type="text"
                      value={item.quantity}
                      onChange={(e) => updateItem(index, "quantity", e.target.value)}
                      placeholder="Số lượng (VD: 14 viên)"
                      className="rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                    />
                    <div className="col-span-2">
                      <input
                        type="text"
                        value={item.instructions}
                        onChange={(e) => updateItem(index, "instructions", e.target.value)}
                        placeholder="Hướng dẫn uống (VD: Uống sau ăn)"
                        className="w-full rounded border border-border px-2.5 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-primary"
                      />
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* Notes */}
          <div className="flex flex-col gap-1">
            <label className="text-sm font-medium text-text-primary">Ghi chú thêm</label>
            <textarea
              rows={3}
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Lưu ý đặc biệt, tái khám..."
              className="w-full rounded-md border border-border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary resize-none"
            />
          </div>

          {mutation.isError && (
            <p className="text-sm text-red-600">Không thể lưu đơn thuốc. Vui lòng thử lại.</p>
          )}
        </div>
      )}
    </Modal>
  );
}
