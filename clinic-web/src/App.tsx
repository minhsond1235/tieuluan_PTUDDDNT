import { Routes, Route, Navigate } from "react-router-dom";

import { LoginPage } from "@/features/auth/pages/LoginPage";

import { AdminLayout } from "@/shared/components/layout/AdminLayout";
import { DoctorLayout } from "@/shared/components/layout/DoctorLayout";
import { PrivateRoute } from "@/shared/components/guards/PrivateRoute";

import { DashboardPage } from "@/features/admin/pages/DashboardPage";
import { DoctorsPage } from "@/features/admin/pages/DoctorsPage";
import { AppointmentsPage as AdminAppointmentsPage } from "@/features/admin/pages/AppointmentsPage";

import { DoctorDashboardPage } from "@/features/doctor/pages/DoctorDashboardPage";
import { SchedulePage } from "@/features/doctor/pages/SchedulePage";
import { AppointmentsPage as DoctorAppointmentsPage } from "@/features/doctor/pages/AppointmentsPage";

export default function App() {
  return (
    <Routes>
      {/* Public */}
      <Route path="/login" element={<LoginPage />} />

      {/* Admin */}
      <Route element={<PrivateRoute allowedRoles={["ADMIN"]} />}>
        <Route element={<AdminLayout />}>
          <Route path="/admin" element={<Navigate to="/admin/dashboard" replace />} />
          <Route path="/admin/dashboard" element={<DashboardPage />} />
          <Route path="/admin/doctors" element={<DoctorsPage />} />
          <Route path="/admin/appointments" element={<AdminAppointmentsPage />} />
        </Route>
      </Route>

      {/* Doctor */}
      <Route element={<PrivateRoute allowedRoles={["DOCTOR"]} />}>
        <Route element={<DoctorLayout />}>
          <Route path="/doctor" element={<Navigate to="/doctor/dashboard" replace />} />
          <Route path="/doctor/dashboard" element={<DoctorDashboardPage />} />
          <Route path="/doctor/schedule" element={<SchedulePage />} />
          <Route path="/doctor/appointments" element={<DoctorAppointmentsPage />} />
        </Route>
      </Route>

      {/* Fallback */}
      <Route path="*" element={<Navigate to="/login" replace />} />
    </Routes>
  );
}
