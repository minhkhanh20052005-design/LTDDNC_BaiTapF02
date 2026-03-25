# Báo cáo Bài tập F02: Triển khai Hệ thống Xác thực (JWT & OTP)

## 1. Tổng quan Dự án
* **Kiến trúc ứng dụng**: Hệ thống sử dụng mô hình Client-Server. Frontend là ứng dụng Mobile (Flutter), Backend là máy chủ API (Node.js/Express) giao tiếp qua chuẩn RESTful API.
* **Cơ sở dữ liệu**: Sử dụng JSON DB đính kèm dạng Local File (`manager.db`) để tối giản việc cấu hình và tăng tính di động khi chấm điểm.
* **Mục tiêu**: Xây dựng một luồng xác thực người dùng hoàn chỉnh, an toàn và hoạt động trơn tru trên thiết bị di động với ba chức năng: Đăng ký (Register), Đăng nhập (Login) và Quên mật khẩu (Forgot Password).

## 2. Các Thư viện & Công nghệ Chính
**Backend (Node.js):**
* `express`: Xây dựng máy chủ API.
* `jsonwebtoken`: Tạo và cấp phát Token (JWT) cho các phiên đăng nhập.
* `bcryptjs`: Băm (Hash) mật khẩu trước khi lưu trữ nhằm chống rò rỉ dữ liệu.
* `nodemailer`: Xử lý giao thức SMTP để gửi thư điện tử chứa mã OTP thật cho người dùng.
* `uuid`: Tạo mã định danh duy nhất (UUID) cho User.

**Frontend (Flutter):**
* `http`: Thực hiện các giao thức rẽ nhánh API (GET/POST).
* `shared_preferences`: Lưu trữ an toàn JWT Token dưới bộ nhớ Local của thiết bị di động.
* `pin_code_fields`: UI component chuyên dụng để nhập mã số OTP một cách tự nhiên.

---

## 3. Cách thức thực hiện các chức năng

### 3.1. Đăng ký tài khoản (Dùng OTP)
Quy trình đăng ký của ứng dụng buộc người dùng phải sở hữu (xác minh định danh) địa chỉ email thực.
**Workflow:**
1. Người dùng điền đầy đủ thông tin (Họ tên, Email, Mật khẩu) kèm xác nhận độ khớp của mật khẩu tại màn hình `RegisterScreen`. App tiền kiểm tra (Validate) định dạng dữ liệu Email, độ dài mật khẩu...
2. App gửi HTTP POST đến `POST /api/auth/register`. Backend rà soát Database xem email đã được đăng ký hay chưa.
3. Nếu Email mới, Backend sinh ngẫu nhiên một mã OTP 6 chữ số, lưu tạm vào Database với TTL (Time To Live) là 5 phút và gọi hàm gửi Email OTP đến hộp thư của client. Trả phản hồi thành công.
4. App chuyển mượt mà tới `OtpScreen`. Người dùng nhập mã số từ email. Sau khi nhập đủ 6 số, app lập tức tự động gửi API `POST /api/auth/register/verify`.
5. Backend đối chiếu mã OTP. Nếu mã OTP khả dụng, Backend dùng thuật toán mã hóa một chiều `bcrypt.hash()` với độ phức tạp (salt) `12` để mã hóa mật khẩu.
6. Record tài khoản chính thức được insert vào cơ sở dữ liệu File JSON. Trả trạng thái thiết lập thành công.
7. App điều hướng người dùng quay lại màn hình đăng nhập.

### 3.2. Đăng nhập (Dùng JWT)
Hệ thống sử dụng cơ chế Token-based Authentication giúp ứng dụng hoạt động theo mô hình stateless (không lưu trữ section phía server).
**Workflow:**
1. Người dùng nhập tài khoản, mật khẩu. App gọi `POST /api/auth/login`.
2. Backend kiểm tra sự tồn tại của Email trong cơ sở dữ liệu. 
3. Nếu tài khoản tồn tại, Backend tiến hành giải mã một chiều: gọi `bcrypt.compare()` để so sánh chuỗi mật khẩu người dùng vừa nhập với mã Hash lưu ở DB.
4. Nếu khớp `true`, Backend sử dụng Secret Key (biến môi trường `.env`) ký tạo ra một định danh `JSON Web Token (JWT)` chứa Payload là `id` và `email`, hiệu lực trong 7 ngày. Trả token về cho thiết bị.
5. App gọi `SharedPreferences` để lưu lại Token độc quyền này. 
6. Đăng nhập thành công, mở khóa màn hình Home. Tại bất kỳ request tiếp theo để tải tài nguyên riêng tư, App lấy Token từ `SharedPreferences` đính thẳng vào header: `Authorization: Bearer <token>`.

### 3.3. Quên mật khẩu (Dùng OTP)
Đây là quy trình bảo mật 3 bước ngặt nghèo nhằm đề phòng kẻ xấu tấn công đổi tài khoản.
**Workflow:**
1. Người dùng chỉ cung cấp Email vào ô "Quên mật khẩu". App gửi `POST /api/auth/forgot-password`.
2. Theo best-practice bảo mật, Backend không báo lỗi nếu email không tồn tại nhằm ngăn chặn hacker do thám (enumeration). Thay vào đó, nếu có User, nó cấp một mã OTP 6 số ngẫu nhiên qua email và trả về cùng thông điệp "Nếu email tồn tại, OTP đã được gửi".
3. Người dùng nhập OTP tại màn hình. App gửi `POST /api/auth/forgot-password/verify`.
4. Trọng tâm cốt lõi của chức năng này: Thay vì cho đổi ngay lập tức, nếu OTP đúng Backend sẽ cấp ra một "Thẻ căn cước ngắn hạn" gọi là `resetToken` (JWT có tính chất riêng `purpose: 'reset_password'`, với TTL rất ngắn khoảng 15 phút).
5. Frontend chuyển qua màn hình Mật Khẩu Mới, ghi nhận và giữ `resetToken` dưới dạng biến bộ nhớ tạm trong thiết kế Stateful Widget.
6. Gõ xong mật khẩu mới, lệnh API `POST /api/auth/reset-password` được phái đi đính kèm `resetToken`.
7. Backend gọi `jwt.verify()` chứng minh Token giả mạo/hết hạn. Đặc biệt xác minh `purpose` phải trùng khớp với `reset_password`.
8. Tại chốt chặn cuối, tìm đúng User từ thông tin giải mã Token tiến hành băm mật khẩu mới (Bcrypt) rồi cập nhật dòng record. Yêu cầu đăng nhập lại ở màn hình Login.

---

## 4. Kiểm soát lỗi, Cleanup và Tối ưu hóa UI/UX
* **Xử lý sự cố nuốt Route Push (Flutter Swallow Route)**: Bàn phím di động thường nảy lên và hạ xuống thay đổi diện tích Scaffold. Việc Navigator nhảy trang song song với Animation bàn phím làm app bị kẹt tĩnh mịch. App đã sử dụng thủ thuật tước quyền focus bàn phím ngay lúc bắt đầu Fetch API + đợi buffer 150 milliseconds.
* **Auto Garbage Collector (Dọn rác tự động)**: File cơ sở dữ liệu JSON tĩnh dễ phình vĩnh viễn với các mã OTP dùng 1 lần. Backend đã cấy thuật toán rà soát & xóa sạch các Record OTP hết thời gian hoặc OTP đã mang key `used: true` cho bất kì truy vấn read/write nào.
* **Exceptions Alert**: Mọi lỗi mạng Timeout (quá 30 giây rớt kẹt) hoặc Backend Error đều được gói thành Map Exception tại Layer `ApiService`, bảo đảm quy tụ lại màn hình và bắn `AlertDialog` cho người dùng nhìn thấy nguyên nhân.
