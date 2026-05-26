import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Search, Star, Briefcase } from "lucide-react";
import { getDoctors } from "@/features/admin/api/doctors.api";
import { Avatar } from "@/shared/components/ui/Avatar";
import { Pagination } from "@/shared/components/ui/Pagination";
import { LoadingSpinner } from "@/shared/components/ui/LoadingSpinner";
import { formatCurrency, formatRating } from "@/core/utils/format.utils";
import { usePagination } from "@/core/hooks/usePagination";

export function DoctorsPage() {
  const [search, setSearch] = useState("");
  const [searchInput, setSearchInput] = useState("");
  const { page, limit, goToPage, reset } = usePagination(1, 10);

  const { data, isPending } = useQuery({
    queryKey: ["doctors", { page, limit, search }],
    queryFn: () =>
      getDoctors({ page, limit, specialization: search || undefined }),
  });

  const handleSearch = () => {
    setSearch(searchInput);
    reset();
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === "Enter") handleSearch();
  };

  return (
    <div className="space-y-5">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-text-primary">Danh sách bác sĩ</h2>
          <p className="text-sm text-text-secondary mt-0.5">
            Tổng {data?.pagination.total ?? 0} bác sĩ
          </p>
        </div>
      </div>

      {/* Search */}
      <div className="flex gap-2">
        <div className="relative flex-1 max-w-sm">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-text-secondary" />
          <input
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="Tìm theo chuyên khoa..."
            className="w-full pl-9 pr-3 py-2 text-sm border border-border rounded-md focus:outline-none focus:ring-2 focus:ring-primary"
          />
        </div>
        <button
          onClick={handleSearch}
          className="px-4 py-2 bg-primary text-white text-sm rounded-md hover:opacity-90 transition-opacity"
        >
          Tìm kiếm
        </button>
      </div>

      {/* Table */}
      <div className="bg-surface rounded-lg border border-border overflow-hidden">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-border bg-gray-50">
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Bác sĩ
              </th>
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Chuyên khoa
              </th>
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Kinh nghiệm
              </th>
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Phí khám
              </th>
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Đánh giá
              </th>
              <th className="px-4 py-3 text-left text-xs font-semibold text-text-secondary uppercase tracking-wider">
                Trạng thái
              </th>
            </tr>
          </thead>
          <tbody>
            {isPending ? (
              <tr>
                <td colSpan={6} className="py-12">
                  <LoadingSpinner />
                </td>
              </tr>
            ) : data?.data.length === 0 ? (
              <tr>
                <td colSpan={6} className="py-12 text-center text-text-secondary">
                  Không tìm thấy bác sĩ nào
                </td>
              </tr>
            ) : (
              data?.data.map((doctor) => (
                <tr
                  key={doctor.id}
                  className="border-b border-border hover:bg-gray-50 transition-colors"
                >
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-3">
                      <Avatar
                        src={doctor.user.avatar}
                        name={doctor.user.name}
                        size="sm"
                      />
                      <span className="font-medium text-text-primary">
                        BS. {doctor.user.name}
                      </span>
                    </div>
                  </td>
                  <td className="px-4 py-3 text-text-secondary">
                    {doctor.specialization}
                  </td>
                  <td className="px-4 py-3">
                    <span className="flex items-center gap-1.5 text-text-secondary">
                      <Briefcase className="h-3.5 w-3.5" />
                      {doctor.experienceYears} năm
                    </span>
                  </td>
                  <td className="px-4 py-3 font-medium text-primary">
                    {formatCurrency(doctor.consultationFee)}
                  </td>
                  <td className="px-4 py-3">
                    <span className="flex items-center gap-1 text-yellow-600">
                      <Star className="h-3.5 w-3.5 fill-yellow-400 text-yellow-400" />
                      {formatRating(doctor.rating)}
                      <span className="text-text-secondary text-xs">
                        ({doctor.reviewCount})
                      </span>
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <span
                      className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${
                        doctor.isAvailable
                          ? "bg-green-50 text-secondary"
                          : "bg-gray-100 text-gray-500"
                      }`}
                    >
                      {doctor.isAvailable ? "Hoạt động" : "Tạm nghỉ"}
                    </span>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>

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
    </div>
  );
}
