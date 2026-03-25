const { db }    = require('../config/database');
const { v4: uuidv4 } = require('uuid');
const crypto = require('crypto');

const OTP_EXPIRY_MINUTES = 5;

/** Generate a cryptographically random 6-digit OTP */
const generateOtp = () => crypto.randomInt(100000, 999999).toString();

/**
 * Create a new OTP for email+type, invalidating previous ones.
 * @returns {string} The generated OTP code
 */
const saveOtp = (email, type) => {
  const otp = generateOtp();
  const expiresAt = new Date(Date.now() + OTP_EXPIRY_MINUTES * 60 * 1000).toISOString();

  db.invalidatePreviousOtps(email, type);
  db.createOtp({ id: uuidv4(), email, otp_code: otp, type, expires_at: expiresAt });

  return otp;
};

/**
 * Verify an OTP. Marks it as used if valid.
 * @returns {{ valid: boolean, message?: string }}
 */
const verifyOtp = (email, otp, type) => {
  const record = db.findValidOtp(email, otp, type);

  if (!record) {
    return { valid: false, message: 'Mã OTP không đúng' };
  }

  if (new Date(record.expires_at) < new Date()) {
    return { valid: false, message: 'Mã OTP đã hết hạn, vui lòng yêu cầu mã mới' };
  }

  db.markOtpUsed(record.id);
  return { valid: true };
};

module.exports = { saveOtp, verifyOtp };
