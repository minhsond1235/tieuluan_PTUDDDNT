import { useNavigate } from "react-router-dom";
import { useAuthStore } from "@/core/stores/auth.store";

export function useAuth() {
  const { user, token, login, logout } = useAuthStore();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate("/login");
  };

  return {
    user,
    token,
    isAuthenticated: !!token,
    login,
    logout: handleLogout,
  };
}
