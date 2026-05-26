import type { LucideIcon } from "lucide-react";
import { cn } from "@/core/utils/cn";

interface StatsCardProps {
  title: string;
  value: number | string;
  icon: LucideIcon;
  color?: "blue" | "green" | "yellow" | "gray";
  loading?: boolean;
}

const colorMap = {
  blue: { bg: "bg-blue-50", icon: "text-primary", border: "border-blue-100" },
  green: { bg: "bg-green-50", icon: "text-secondary", border: "border-green-100" },
  yellow: { bg: "bg-yellow-50", icon: "text-yellow-600", border: "border-yellow-100" },
  gray: { bg: "bg-gray-50", icon: "text-gray-500", border: "border-gray-200" },
};

export function StatsCard({
  title,
  value,
  icon: Icon,
  color = "blue",
  loading = false,
}: StatsCardProps) {
  const colors = colorMap[color];

  return (
    <div className={cn("bg-surface rounded-lg border p-5 flex items-start gap-4", colors.border)}>
      <div className={cn("h-11 w-11 rounded-lg flex items-center justify-center flex-shrink-0", colors.bg)}>
        <Icon className={cn("h-5 w-5", colors.icon)} />
      </div>
      <div>
        <p className="text-sm text-text-secondary">{title}</p>
        {loading ? (
          <div className="h-7 w-16 bg-gray-100 rounded animate-pulse mt-1" />
        ) : (
          <p className="text-2xl font-bold text-text-primary mt-0.5">{value}</p>
        )}
      </div>
    </div>
  );
}
