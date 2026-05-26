export const formatCurrency = (amount: number) =>
  new Intl.NumberFormat("vi-VN", { style: "currency", currency: "VND" }).format(amount);

export const formatPhone = (phone: string) =>
  phone.replace(/(\d{4})(\d{3})(\d{3})/, "$1 $2 $3");

export const formatRating = (rating: number) => rating.toFixed(1);
