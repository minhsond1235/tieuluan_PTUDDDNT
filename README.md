# ClinicBook – Hệ thống quản lý phòng khám

Monorepo gồm 3 phần:

| Thư mục | Công nghệ | Vai trò |
|---|---|---|
| `clinic-backend/` | Node.js, Express, Prisma, PostgreSQL | REST API + Socket.IO |
| `clinic-web/` | React, TypeScript, Tailwind CSS, Vite | Dashboard bác sĩ & admin |
| `clinic_app/` | Flutter | App di động bệnh nhân |

---

## Yêu cầu cài đặt trước

| Công cụ | Phiên bản tối thiểu | Link |
|---|---|---|
| Node.js | 18+ | https://nodejs.org |
| Flutter SDK | 3.11.4+ | https://flutter.dev/docs/get-started/install |
| Android Studio / Xcode | mới nhất | để chạy emulator |
| Git | bất kỳ | https://git-scm.com |

> Database dùng **PostgreSQL trên Neon** (cloud) – không cần cài PostgreSQL local.

---

## 1. Clone repo

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
cd YOUR_REPO_NAME
```

---

## 2. Cài đặt Backend

```bash
cd clinic-backend
npm install
```

Tạo file `.env` từ template:

```bash
cp .env.example .env
```

Mở `.env` và điền đầy đủ các giá trị:

```env
PORT=3000
NODE_ENV=development

# Lấy từ Neon dashboard (https://neon.tech)
DATABASE_URL="postgresql://USER:PASSWORD@HOST/DBNAME?sslmode=require"

JWT_SECRET=bat_ky_chuoi_bi_mat_nao
JWT_EXPIRES_IN=7d

ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173

# Lấy từ Cloudinary dashboard (https://cloudinary.com)
CLOUDINARY_CLOUD_NAME=...
CLOUDINARY_API_KEY=...
CLOUDINARY_API_SECRET=...

# Gmail App Password (không phải mật khẩu Gmail thường)
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=xxxx xxxx xxxx xxxx

# Lấy từ OpenAI platform
OPENAI_API_KEY=sk-...
```

Đồng bộ schema database:

```bash
npm run db:generate   # generate Prisma client
npm run db:push       # tạo/cập nhật bảng trên Neon
```

Chạy server:

```bash
npm run dev           # http://localhost:3000
```

---

## 3. Cài đặt Web (Dashboard)

```bash
cd clinic-web
npm install
npm run dev           # http://localhost:5173
```

---

## 4. Cài đặt Flutter App

```bash
cd clinic_app
flutter pub get
```

### Cấu hình địa chỉ API

Mở file `lib/core/constants/api_constants.dart`:

```dart
static String get baseUrl {
  if (kIsWeb) return 'http://localhost:3000';
  try {
    // Android Emulator → tự động dùng 10.0.2.2
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
  } catch (_) {}
  return 'http://localhost:3000';
}
```

| Môi trường | URL cần dùng |
|---|---|
| Android Emulator | `http://10.0.2.2:3000` (đã tự động) |
| iOS Simulator | `http://localhost:3000` (đã tự động) |
| Điện thoại thật | Đổi thành IP máy tính, ví dụ `http://192.168.1.x:3000` |

Chạy app:

```bash
flutter run             # chọn thiết bị nếu có nhiều
flutter run -d chrome   # chạy trên web
```

---

## Thứ tự chạy đúng

```
1. Backend   (npm run dev)   → cổng 3000
2. Web       (npm run dev)   → cổng 5173
3. Flutter   (flutter run)   → emulator / thiết bị
```

---

## Tài khoản mặc định

> Tự tạo tài khoản qua app hoặc seed database nếu có.

---

## Các lệnh hay dùng

```bash
# Backend
npm run db:studio      # mở Prisma Studio xem dữ liệu trực quan
npm run db:migrate     # tạo migration mới khi thay đổi schema

# Flutter
flutter clean          # xóa cache khi gặp lỗi lạ
flutter pub upgrade    # cập nhật packages
```
