import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";
import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router-dom";
import { AlertCircle } from "lucide-react";
import { login } from "@/features/auth/api/auth.api";
import { useAuthStore } from "@/core/stores/auth.store";
import { Button } from "@/shared/components/ui/Button";
import { Input } from "@/shared/components/ui/Input";

const schema = z.object({
  email: z.string().email("Email không hợp lệ"),
  password: z.string().min(1, "Vui lòng nhập mật khẩu"),
});

type FormData = z.infer<typeof schema>;

export function LoginForm() {
  const navigate = useNavigate();
  const authLogin = useAuthStore((s) => s.login);

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<FormData>({ resolver: zodResolver(schema) });

  const mutation = useMutation({
    mutationFn: login,
    onSuccess: ({ user, token }) => {
      authLogin(user, token);
      if (user.role === "ADMIN") navigate("/admin/dashboard");
      else if (user.role === "DOCTOR") navigate("/doctor/dashboard");
      else {
        mutation.reset();
        throw new Error("Tài khoản này không có quyền truy cập");
      }
    },
  });

  const onSubmit = (data: FormData) => mutation.mutate(data);

  const errorMessage =
    mutation.error instanceof Error
      ? mutation.error.message
      : mutation.isError
        ? "Email hoặc mật khẩu không đúng"
        : null;

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
      <Input
        id="email"
        label="Email"
        type="email"
        placeholder="admin@clinic.com"
        error={errors.email?.message}
        {...register("email")}
      />
      <Input
        id="password"
        label="Mật khẩu"
        type="password"
        placeholder="••••••••"
        error={errors.password?.message}
        {...register("password")}
      />

      {errorMessage && (
        <div className="flex items-center gap-2 p-3 rounded-md bg-red-50 text-red-700 text-sm">
          <AlertCircle className="h-4 w-4 flex-shrink-0" />
          {errorMessage}
        </div>
      )}

      <Button
        type="submit"
        loading={mutation.isPending}
        className="w-full mt-2"
        size="lg"
      >
        Đăng nhập
      </Button>
    </form>
  );
}
