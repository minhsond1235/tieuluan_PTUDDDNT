import { STATUS_COLORS, STATUS_LABELS } from "@/core/constants/app.constants";

interface BadgeProps {
  status: string;
}

export function StatusBadge({ status }: BadgeProps) {
  const colors = STATUS_COLORS[status] ?? { bg: "#F3F4F6", text: "#6B7280" };
  const label = STATUS_LABELS[status] ?? status;

  return (
    <span
      className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
      style={{ backgroundColor: colors.bg, color: colors.text }}
    >
      {label}
    </span>
  );
}
