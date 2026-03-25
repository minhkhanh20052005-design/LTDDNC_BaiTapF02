const bcrypt   = require('bcryptjs');
const jwt      = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const { db }             = require('../config/database');
const { saveOtp, verifyOtp } = require('../services/otpService');
const { sendOtpEmail }   = require('../services/emailService');

// ────────────────────────────────────────────────────────────────────────────
// Helpers
// ────────────────────────────────────────────────────────────────────────────
const signToken = (payload, expiresIn) =>
  jwt.sign(payload, process.env.JWT_SECRET, {
    expiresIn: expiresIn || process.env.JWT_EXPIRES_IN,
  });

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/register  — step 1: validate & send OTP
// ────────────────────────────────────────────────────────────────────────────
const register = async (req, res) => {
  try {
    const { full_name, email, password } = req.body;

    if (!full_name?.trim() || !email?.trim() || !password) {
      return res.status(400).json({ success: false, message: 'Vui lòng điền đầy đủ thông tin' });
    }
    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Mật khẩu phải có ít nhất 6 ký tự' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    if (db.findUserByEmail(normalizedEmail)) {
      return res.status(409).json({ success: false, message: 'Email đã được sử dụng' });
    }

    const otp = saveOtp(normalizedEmail, 'register');
    await sendOtpEmail(normalizedEmail, otp, 'register');

    return res.json({
      success: true,
      message: 'Mã OTP đã được gửi đến email của bạn (kiểm tra console nếu dùng dev mode)',
    });
  } catch (err) {
    console.error('[register]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/register/verify  — step 2: verify OTP → create account
// ────────────────────────────────────────────────────────────────────────────
const registerVerify = async (req, res) => {
  try {
    const { full_name, email, password, otp } = req.body;

    if (!full_name?.trim() || !email?.trim() || !password || !otp) {
      return res.status(400).json({ success: false, message: 'Thiếu thông tin' });
    }

    const normalizedEmail = email.trim().toLowerCase();

    if (db.findUserByEmail(normalizedEmail)) {
      return res.status(409).json({ success: false, message: 'Email đã được sử dụng' });
    }

    const result = verifyOtp(normalizedEmail, otp.trim(), 'register');
    if (!result.valid) {
      return res.status(400).json({ success: false, message: result.message });
    }

    const password_hash = await bcrypt.hash(password, 12);
    db.createUser({ id: uuidv4(), full_name: full_name.trim(), email: normalizedEmail, password_hash });

    return res.status(201).json({
      success: true,
      message: 'Đăng ký thành công! Bạn có thể đăng nhập ngay.',
    });
  } catch (err) {
    console.error('[registerVerify]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/login
// ────────────────────────────────────────────────────────────────────────────
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email?.trim() || !password) {
      return res.status(400).json({ success: false, message: 'Vui lòng nhập email và mật khẩu' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const user = db.findUserByEmail(normalizedEmail);
    if (!user) {
      return res.status(401).json({ success: false, message: 'Email hoặc mật khẩu không đúng' });
    }

    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Email hoặc mật khẩu không đúng' });
    }

    const token = signToken({ id: user.id, email: user.email });

    return res.json({
      success: true,
      message: 'Đăng nhập thành công',
      data: {
        token,
        user: { id: user.id, full_name: user.full_name, email: user.email },
      },
    });
  } catch (err) {
    console.error('[login]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/forgot-password
// ────────────────────────────────────────────────────────────────────────────
const forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;
    if (!email?.trim()) {
      return res.status(400).json({ success: false, message: 'Vui lòng nhập email' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const user = db.findUserByEmail(normalizedEmail);

    // Security: don't reveal if email exists
    if (!user) {
      return res.json({ success: true, message: 'Nếu email tồn tại, mã OTP sẽ được gửi đến' });
    }

    const otp = saveOtp(normalizedEmail, 'forgot');
    await sendOtpEmail(normalizedEmail, otp, 'forgot');

    return res.json({ success: true, message: 'Mã OTP đã được gửi đến email của bạn' });
  } catch (err) {
    console.error('[forgotPassword]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/forgot-password/verify
// ────────────────────────────────────────────────────────────────────────────
const forgotPasswordVerify = async (req, res) => {
  try {
    const { email, otp } = req.body;
    if (!email?.trim() || !otp?.trim()) {
      return res.status(400).json({ success: false, message: 'Thiếu thông tin' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const result = verifyOtp(normalizedEmail, otp.trim(), 'forgot');
    if (!result.valid) {
      return res.status(400).json({ success: false, message: result.message });
    }

    const resetToken = signToken(
      { email: normalizedEmail, purpose: 'reset_password' },
      process.env.RESET_TOKEN_EXPIRES_IN || '15m',
    );

    return res.json({
      success: true,
      message: 'Xác nhận OTP thành công',
      data: { resetToken },
    });
  } catch (err) {
    console.error('[forgotPasswordVerify]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// POST /api/auth/reset-password
// ────────────────────────────────────────────────────────────────────────────
const resetPassword = async (req, res) => {
  try {
    const { resetToken, newPassword } = req.body;
    if (!resetToken || !newPassword) {
      return res.status(400).json({ success: false, message: 'Thiếu thông tin' });
    }
    if (newPassword.length < 6) {
      return res.status(400).json({ success: false, message: 'Mật khẩu phải có ít nhất 6 ký tự' });
    }

    let decoded;
    try { decoded = jwt.verify(resetToken, process.env.JWT_SECRET); }
    catch (_e) { return res.status(401).json({ success: false, message: 'Token không hợp lệ hoặc đã hết hạn' }); }

    if (decoded.purpose !== 'reset_password') {
      return res.status(401).json({ success: false, message: 'Token không hợp lệ' });
    }

    const password_hash = await bcrypt.hash(newPassword, 12);
    db.updateUserPassword(decoded.email, password_hash);

    return res.json({ success: true, message: 'Đặt lại mật khẩu thành công! Vui lòng đăng nhập.' });
  } catch (err) {
    console.error('[resetPassword]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

// ────────────────────────────────────────────────────────────────────────────
// GET /api/auth/me  — protected
// ────────────────────────────────────────────────────────────────────────────
const getMe = async (req, res) => {
  try {
    const user = db.findUserById(req.user.id);
    if (!user) return res.status(404).json({ success: false, message: 'Không tìm thấy người dùng' });
    const { password_hash, ...safeUser } = user;
    return res.json({ success: true, data: { user: safeUser } });
  } catch (err) {
    console.error('[getMe]', err);
    return res.status(500).json({ success: false, message: 'Lỗi server' });
  }
};

module.exports = {
  register, registerVerify, login,
  forgotPassword, forgotPasswordVerify, resetPassword, getMe,
};
