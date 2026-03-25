/**
 * Pure JavaScript, file-based JSON database.
 * No native modules required — works on any OS without build tools.
 *
 * Schema:
 *   users: [{ id, full_name, email, password_hash, created_at }]
 *   otps:  [{ id, email, otp_code, type, expires_at, used, created_at }]
 */

const fs   = require('fs');
const path = require('path');

const DB_PATH = path.resolve(process.env.DB_PATH || './data/manager.json');

// ── Ensure data directory & file exist ───────────────────────────────────────
const ensureDb = () => {
  const dir = path.dirname(DB_PATH);
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });

  if (!fs.existsSync(DB_PATH)) {
    fs.writeFileSync(DB_PATH, JSON.stringify({ users: [], otps: [] }, null, 2));
  }
};

// ── Read / Write helpers ─────────────────────────────────────────────────────
const readDb = () => {
  ensureDb();
  return JSON.parse(fs.readFileSync(DB_PATH, 'utf8'));
};

const writeDb = (data) => {
  fs.writeFileSync(DB_PATH, JSON.stringify(data, null, 2));
};

// ── Table helpers ─────────────────────────────────────────────────────────────
const getUsers = () => readDb().users;
const getOtps  = () => readDb().otps;

const saveUsers = (users) => {
  const db = readDb();
  db.users = users;
  writeDb(db);
};

const saveOtps = (otps) => {
  const db = readDb();
  db.otps = otps;
  writeDb(db);
};

// ── Exported DB API ───────────────────────────────────────────────────────────
const db = {
  // Users
  findUserByEmail: (email) =>
    getUsers().find((u) => u.email === email) || null,

  findUserById: (id) =>
    getUsers().find((u) => u.id === id) || null,

  createUser: ({ id, full_name, email, password_hash }) => {
    const users = getUsers();
    const user = { id, full_name, email, password_hash, created_at: new Date().toISOString() };
    users.push(user);
    saveUsers(users);
    return user;
  },

  updateUserPassword: (email, password_hash) => {
    const users = getUsers().map((u) =>
      u.email === email ? { ...u, password_hash } : u
    );
    saveUsers(users);
  },

  // OTPs
  cleanupExpiredOtps: () => {
    const now = new Date();
    // Giữ lại những OTP CHƯA dùng VÀ CHƯA quá hạn
    const otps = getOtps().filter((o) => !o.used && new Date(o.expires_at) >= now);
    saveOtps(otps);
  },

  invalidatePreviousOtps: (email, type) => {
    const otps = getOtps().map((o) =>
      o.email === email && o.type === type && !o.used ? { ...o, used: true } : o
    );
    saveOtps(otps);
    db.cleanupExpiredOtps(); // Dọn rác sau khi vô hiệu hóa
  },

  createOtp: ({ id, email, otp_code, type, expires_at }) => {
    db.cleanupExpiredOtps(); // Dọn rác trước khi thêm mới
    const otps = getOtps();
    const otp = { id, email, otp_code, type, expires_at, used: false, created_at: new Date().toISOString() };
    otps.push(otp);
    saveOtps(otps);
    return otp;
  },

  findValidOtp: (email, otp_code, type) => {
    db.cleanupExpiredOtps(); // Dọn rác
    return getOtps()
      .filter((o) => o.email === email && o.otp_code === otp_code && o.type === type && !o.used)
      .sort((a, b) => new Date(b.created_at) - new Date(a.created_at))[0] || null;
  },

  markOtpUsed: (id) => {
    const otps = getOtps().map((o) => (o.id === id ? { ...o, used: true } : o));
    saveOtps(otps);
    db.cleanupExpiredOtps(); // Dọn rác sau khi dùng
  },
};

const initializeDatabase = () => {
  ensureDb();
  console.log('✅ Database initialized:', DB_PATH);
};

module.exports = { db, initializeDatabase };
