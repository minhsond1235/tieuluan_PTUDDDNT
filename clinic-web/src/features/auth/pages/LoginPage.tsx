import { Navigate } from "react-router-dom";
import { Stethoscope } from "lucide-react";
import { LoginForm } from "@/features/auth/components/LoginForm";
import { useAuthStore } from "@/core/stores/auth.store";

export function LoginPage() {
  const { token, user } = useAuthStore();

  if (token && user) {
    if (user.role === "ADMIN") return <Navigate to="/admin/dashboard" replace />;
    if (user.role === "DOCTOR") return <Navigate to="/doctor/dashboard" replace />;
  }

  return (
    <div className="min-h-screen bg-background flex items-center justify-center px-4">
      <div className="w-full max-w-md">
        {/* Card */}
        <div className="bg-surface rounded-xl shadow-lg px-8 py-10">
          {/* Logo */}
          <div className="flex flex-col items-center mb-8">
            <div className="h-14 w-14 rounded-2xl bg-primary flex items-center justify-center mb-3">
              <Stethoscope className="h-8 w-8 text-white" />
            </div>
            <h1 className="text-2xl font-bold text-text-primary">ClinicBook Admin</h1>
            <p className="text-sm text-text-secondary mt-1">
              Hệ thống quản lý phòng khám
            </p>
          </div>

          <LoginForm />
        </div>

        <p className="text-center text-xs text-text-secondary mt-6">
          © 2024 ClinicBook. All rights reserved.
        </p>
      </div>
    </div>
  );
}
