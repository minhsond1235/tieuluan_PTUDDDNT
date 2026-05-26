import { useQuery } from "@tanstack/react-query";
import { Users, CalendarDays, Clock, CheckCircle } from "lucide-react";
import { StatsCard } from "@/features/admin/components/StatsCard";
import { AppointmentTable } from "@/features/admin/components/AppointmentTable";
import { DoctorCard } from "@/features/admin/components/DoctorCard";
import { getDoctors } from "@/features/admin/api/doctors.api";
import { getAdminAppointments } from "@/features/admin/api/appointments.api";
import { todayStr } from "@/core/utils/date.utils";

export function DashboardPage() {
  const today = todayStr();

  const { data: doctorsData, isPending: doctorsLoading } = useQuery({
    queryKey: ["doctors", { page: 1, limit: 5 }],
    queryFn: () => getDoctors({ page: 1, limit: 5 }),
  });

  const { data: appointmentsData, isPending: appsLoading } = useQuery({
    queryKey: ["admin-appointments", { date: today }],
    queryFn: () => getAdminAppointments({ date: today, page: 1, limit: 50 }),
  });

  const appointments = appointmentsData?.data ?? [];
  const totalDoctors = doctorsData?.pagination.total ?? 0;
  const todayTotal = appointmentsData?.pagination.total ?? 0;
  const pending = appointments.filter((a) => a.status === "PENDING").length;
  const completed = appointments.filter((a) => a.status === "COMPLETED").length;

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-text-primary">Tổng quan</h2>
        <p className="text-sm text-text-secondary mt-0.5">
          Dữ liệu hôm nay, {new Date().toLocaleDateString("vi-VN")}
        </p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-4 gap-4">
        <StatsCard
          title="Tổng bác sĩ"
          value={totalDoctors}
          icon={Users}
          color="blue"
          loading={doctorsLoading}
        />
        <StatsCard
          title="Lịch hẹn hôm nay"
          value={todayTotal}
          icon={CalendarDays}
          color="green"
          loading={appsLoading}
        />
        <StatsCard
          title="Đang chờ xác nhận"
          value={pending}
          icon={Clock}
          color="yellow"
          loading={appsLoading}
        />
        <StatsCard
          title="Hoàn thành"
          value={completed}
          icon={CheckCircle}
          color="gray"
          loading={appsLoading}
        />
      </div>

      <div className="grid grid-cols-3 gap-6">
        {/* Today's appointments */}
        <div className="col-span-2 bg-surface rounded-lg border border-border">
          <div className="px-5 py-4 border-b border-border">
            <h3 className="font-semibold text-text-primary">Lịch hẹn hôm nay</h3>
          </div>
          <AppointmentTable
            appointments={appointments}
            loading={appsLoading}
            limit={10}
          />
        </div>

        {/* Doctors */}
        <div className="bg-surface rounded-lg border border-border">
          <div className="px-5 py-4 border-b border-border">
            <h3 className="font-semibold text-text-primary">Danh sách bác sĩ</h3>
          </div>
          <div className="px-5 py-2">
            {doctorsLoading ? (
              <div className="py-8 text-center text-text-secondary text-sm">
                Đang tải...
              </div>
            ) : doctorsData?.data.length === 0 ? (
              <div className="py-8 text-center text-text-secondary text-sm">
                Chưa có bác sĩ nào
              </div>
            ) : (
              doctorsData?.data.map((d) => <DoctorCard key={d.id} doctor={d} />)
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
