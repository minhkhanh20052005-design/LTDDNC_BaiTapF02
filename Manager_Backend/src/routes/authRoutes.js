const express = require('express');
const router  = express.Router();

const {
  register,
  registerVerify,
  login,
  forgotPassword,
  forgotPasswordVerify,
  resetPassword,
  getMe,
} = require('../controllers/authController');
const { authenticateToken } = require('../middleware/authMiddleware');

// ── Public routes ────────────────────────────────────────────────────────────
router.post('/register',                register);
router.post('/register/verify',         registerVerify);
router.post('/login',                   login);
router.post('/forgot-password',         forgotPassword);
router.post('/forgot-password/verify',  forgotPasswordVerify);
router.post('/reset-password',          resetPassword);

// ── Protected routes (JWT required) ─────────────────────────────────────────
router.get('/me', authenticateToken, getMe);

module.exports = router;
