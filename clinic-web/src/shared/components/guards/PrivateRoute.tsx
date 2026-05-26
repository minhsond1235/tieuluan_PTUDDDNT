import { Navigate, Outlet } from "react-router-dom";
import { useAuthStore } from "@/core/stores/auth.store";
import type { UserRole } from "@/shared/types/user.types";
import { PageLoader } from "@/shared/components/ui/LoadingSpinner";

interface PrivateRouteProps {
  allowedRoles: UserRole[];
}

export function PrivateRoute({ allowedRoles }: PrivateRouteProps) {
  const { user, token } = useAuthStore();

  if (!token || !user) {
    return <Navigate to="/login" replace />;
  }

  if (!allowedRoles.includes(user.role)) {
    return <Navigate to="/login" replace />;
  }

  return <Outlet />;
}

export function LoadingRoute() {
  return <PageLoader />;
}
