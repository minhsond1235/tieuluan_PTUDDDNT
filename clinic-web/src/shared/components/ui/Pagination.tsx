import { ChevronLeft, ChevronRight } from "lucide-react";
import { cn } from "@/core/utils/cn";

interface PaginationProps {
  page: number;
  totalPages: number;
  onPageChange: (page: number) => void;
  total?: number;
  limit?: number;
}

export function Pagination({
  page,
  totalPages,
  onPageChange,
  total,
  limit,
}: PaginationProps) {
  if (totalPages <= 1) return null;

  const pages = Array.from({ length: totalPages }, (_, i) => i + 1);
  const showPages = pages.filter(
    (p) => p === 1 || p === totalPages || Math.abs(p - page) <= 1
  );

  return (
    <div className="flex items-center justify-between px-4 py-3 border-t border-border">
      {total != null && limit != null && (
        <p className="text-sm text-text-secondary">
          Hiển thị {Math.min((page - 1) * limit + 1, total)}–
          {Math.min(page * limit, total)} trong {total} kết quả
        </p>
      )}
      <div className="flex items-center gap-1 ml-auto">
        <button
          onClick={() => onPageChange(page - 1)}
          disabled={page === 1}
          className="p-1.5 rounded-md hover:bg-gray-100 disabled:opacity-40 disabled:cursor-not-allowed"
        >
          <ChevronLeft className="h-4 w-4" />
        </button>

        {showPages.map((p, i) => {
          const prev = showPages[i - 1];
          return (
            <span key={p} className="flex items-center gap-1">
              {prev != null && p - prev > 1 && (
                <span className="px-1 text-text-secondary text-sm">…</span>
              )}
              <button
                onClick={() => onPageChange(p)}
                className={cn(
                  "min-w-[32px] h-8 rounded-md text-sm font-medium transition-colors",
                  p === page
                    ? "bg-primary text-white"
                    : "hover:bg-gray-100 text-text-primary"
                )}
              >
                {p}
              </button>
            </span>
          );
        })}

        <button
          onClick={() => onPageChange(page + 1)}
          disabled={page === totalPages}
          className="p-1.5 rounded-md hover:bg-gray-100 disabled:opacity-40 disabled:cursor-not-allowed"
        >
          <ChevronRight className="h-4 w-4" />
        </button>
      </div>
    </div>
  );
}
