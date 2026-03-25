# Manager Backend

Backend API for **Manager App** (Flutter) — cung cấp xác thực với OTP, JWT.

## Tech Stack
- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: SQLite (better-sqlite3, file-based)
- **Auth**: JWT (jsonwebtoken) + bcryptjs
- **OTP/Email**: Nodemailer (dev: log to console)

## Cấu Trúc
```
Manager_Backend/
├── src/
│   ├── config/       # database.js
│   ├── controllers/  # authController.js
│   ├── middleware/   # authMiddleware.js
│   ├── routes/       # authRoutes.js
│   └── services/     # emailService.js, otpService.js
├── data/             # manager.db (auto-created)
├── .env
├── package.json
└── server.js
```

## Cài Đặt & Chạy

```bash
cd Manager_Backend
npm install
npm run dev    # http://localhost:3000
```

## API Endpoints

| Method | Endpoint | Mô tả |
|--------|----------|--------|
| POST | `/api/auth/register` | Gửi OTP đăng ký |
| POST | `/api/auth/register/verify` | Xác nhận OTP → tạo tài khoản |
| POST | `/api/auth/login` | Đăng nhập → nhận JWT |
| POST | `/api/auth/forgot-password` | Gửi OTP reset |
| POST | `/api/auth/forgot-password/verify` | Xác nhận OTP → nhận reset token |
| POST | `/api/auth/reset-password` | Đặt mật khẩu mới |
| GET  | `/api/auth/me` | Lấy info user (cần Bearer JWT) |
| GET  | `/api/health` | Health check |

## OTP trong Dev Mode
OTP được **in ra console** khi không có SMTP thật. Xem log khi request đến `/register` hoặc `/forgot-password`.

## Cấu Hình Email Thật (Tuỳ Chọn)
Trong `.env`:
```
EMAIL_USER=you@gmail.com
EMAIL_PASS=app_password_from_google
```
Tạo App Password: Google Account → Security → 2FA → App Passwords.
