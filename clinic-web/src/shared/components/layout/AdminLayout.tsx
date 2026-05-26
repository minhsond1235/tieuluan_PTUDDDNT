import { NavLink, Outlet } from "react-router-dom";
import {
  LayoutDashboard,
  UserRound,
  CalendarDays,
  LogOut,
  Stethoscope,
} from "lucide-react";
import { useAuth } from "@/core/hooks/useAuth";
import { Avatar } from "@/shared/components/ui/Avatar";
import { cn } from "@/core/utils/cn";

const navItems = [
  { to: "/admin/dashboard", icon: LayoutDashboard, label: "Tổng quan" },
  { to: "/admin/doctors", icon: UserRound, label: "Bác sĩ" },
  { to: "/admin/appointments", icon: CalendarDays, label: "Lịch hẹn" },
];

export function AdminLayout() {
  const { user, logout } = useAuth();

  return (
    <div className="flex h-screen bg-background overflow-hidden">
      {/* Sidebar */}
      <aside className="w-60 flex-shrink-0 bg-sidebar flex flex-col">
        {/* Logo */}
        <div className="flex items-center gap-2.5 px-5 h-16 border-b border-white/10">
          <div className="h-8 w-8 rounded-lg bg-primary flex items-center justify-center">
            <Stethoscope className="h-5 w-5 text-white" />
          </div>
          <span className="text-white font-semibold text-sm">ClinicBook</span>
        </div>

        {/* Nav */}
        <nav className="flex-1 px-3 py-4 space-y-1">
          {navItems.map(({ to, icon: Icon, label }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                cn(
                  "flex items-center gap-3 px-3 py-2.5 rounded-md text-sm font-medium transition-colors",
                  isActive
                    ? "bg-primary text-white"
                    : "text-sidebar-text hover:bg-white/10 hover:text-white"
                )
              }
            >
              <Icon className="h-4 w-4 flex-shrink-0" />
              {label}
            </NavLink>
          ))}
        </nav>

        {/* User info */}
        <div className="p-3 border-t border-white/10">
          <div className="flex items-center gap-3 px-2 py-2 rounded-md">
            <Avatar src={user?.avatar} name={user?.name ?? "A"} size="sm" />
            <div className="flex-1 min-w-0">
              <p className="text-white text-xs font-medium truncate">{user?.name}</p>
              <p className="text-sidebar-text text-xs truncate">Quản trị viên</p>
            </div>
            <button
              onClick={logout}
              className="text-sidebar-text hover:text-white transition-colors"
              title="Đăng xuất"
            >
              <LogOut className="h-4 w-4" />
            </button>
          </div>
        </div>
      </aside>

      {/* Main */}
      <div className="flex-1 flex flex-col min-w-0">
        <header className="h-16 bg-surface border-b border-border flex items-center px-6">
          <h1 className="text-base font-semibold text-text-primary">
            Hệ thống quản lý phòng khám
          </h1>
        </header>
        <main className="flex-1 overflow-y-auto p-6">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
