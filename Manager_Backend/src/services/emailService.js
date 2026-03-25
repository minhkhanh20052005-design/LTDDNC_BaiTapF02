const nodemailer = require('nodemailer');

/**
 * Send OTP via email (Nodemailer).
 * In dev mode (no real SMTP configured) the OTP is just logged to console.
 */
const sendOtpEmail = async (email, otp, type) => {
  const isRegister = type === 'register';
  const subject   = isRegister ? 'Xác Nhận Đăng Ký Tài Khoản' : 'Đặt Lại Mật Khẩu';
  const action    = isRegister ? 'xác nhận đăng ký' : 'đặt lại mật khẩu';

  const html = `
    <div style="font-family:Arial,sans-serif;max-width:560px;margin:auto;padding:20px;">
      <div style="background:linear-gradient(135deg,#1E3C72,#2A5298);padding:30px;border-radius:14px;text-align:center;">
        <h1 style="color:#fff;margin:0;font-size:26px;">Manager App</h1>
        <p  style="color:rgba(255,255,255,.7);margin:6px 0 0;">Hệ thống xác thực</p>
      </div>
      <div style="padding:30px;background:#f7f9fc;border-radius:14px;margin-top:16px;">
        <h2 style="color:#1E3C72;margin-top:0;">Mã OTP của bạn</h2>
        <p  style="color:#555;">Sử dụng mã dưới đây để <strong>${action}</strong>:</p>
        <div style="background:#fff;border:2px dashed #1E3C72;border-radius:10px;
                    padding:22px;text-align:center;margin:20px 0;">
          <span style="font-size:40px;font-weight:800;letter-spacing:12px;color:#1E3C72;">
            ${otp}
          </span>
        </div>
        <p style="color:#999;font-size:13px;">⏰ Mã có hiệu lực trong <strong>5 phút</strong></p>
        <p style="color:#999;font-size:13px;">🔒 Không chia sẻ mã này với bất kỳ ai</p>
      </div>
      <p style="text-align:center;color:#bbb;font-size:12px;margin-top:16px;">
        Manager App &copy; ${new Date().getFullYear()}
      </p>
    </div>
  `;

  // ── Always log OTP to console for dev/testing ───────────────────────────
  console.log('\n┌─────────────────────────────────────────┐');
  console.log(`│  📧 OTP [${type.toUpperCase().padEnd(8)}]                     │`);
  console.log(`│  To : ${email.padEnd(33)}│`);
  console.log(`│  OTP: ${otp.padEnd(33)}│`);
  console.log('│  TTL: 5 minutes                         │');
  console.log('└─────────────────────────────────────────┘\n');

  // ── Try sending real email if SMTP is configured ────────────────────────
  const isSmtpConfigured =
    process.env.EMAIL_USER &&
    process.env.EMAIL_PASS &&
    !process.env.EMAIL_USER.includes('your_email');

  if (isSmtpConfigured) {
    try {
      const transporter = nodemailer.createTransport({
        host   : process.env.EMAIL_HOST,
        port   : parseInt(process.env.EMAIL_PORT) || 587,
        secure : false,
        auth   : { user: process.env.EMAIL_USER, pass: process.env.EMAIL_PASS },
      });
      await transporter.sendMail({
        from   : process.env.EMAIL_FROM,
        to     : email,
        subject,
        html,
      });
      console.log(`✅ Email sent to ${email}`);
    } catch (err) {
      console.warn(`⚠️  Email failed (OTP still logged above): ${err.message}`);
    }
  }
};

module.exports = { sendOtpEmail };
