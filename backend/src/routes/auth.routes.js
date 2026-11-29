const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const rateLimit = require('express-rate-limit');

const pool = require('../config/db');
const auth = require('../middleware/requireAuth');

const router = express.Router();

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 15,
  standardHeaders: true,
  legacyHeaders: false
});

const cookieOptions = () => ({
  httpOnly: true,
  secure: process.env.COOKIE_SECURE === 'true',
  sameSite: 'lax',
  path: '/',
  maxAge: 8 * 60 * 60 * 1000
});

const isValidEmail = value =>
  typeof value === 'string' &&
  value.trim().length <= 254 &&
  /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());

const isValidPassword = value =>
  typeof value === 'string' &&
  value.length >= 10 &&
  Buffer.byteLength(value, 'utf8') <= 72;

const userResponse = row => ({
  id: row.id,
  fullName: row.full_name,
  email: row.email,
  role: row.role
});

function login(res, user) {
  const token = jwt.sign(
    {
      id: user.id,
      email: user.email,
      role: user.role
    },
    process.env.JWT_SECRET,
    {
      expiresIn: process.env.JWT_EXPIRES_IN || '8h',
      algorithm: 'HS256'
    }
  );

  res.cookie('flight_session', token, cookieOptions());
}

// Register
router.post('/register', limiter, async (req, res, next) => {
  try {
    const body = req.body || {};

    const fullName =
      typeof body.fullName === 'string'
        ? body.fullName.trim()
        : '';

    const email =
      typeof body.email === 'string'
        ? body.email.trim().toLowerCase()
        : '';

    const password = body.password;

    if (
      fullName.length < 2 ||
      fullName.length > 100 ||
      !isValidEmail(email) ||
      !isValidPassword(password)
    ) {
      return res.status(400).json({
        message:
          'Enter a valid name (2–100 characters), email, and password (10–72 bytes).'
      });
    }

    const hash = await bcrypt.hash(password, 12);

    try {
      const [result] = await pool.execute(
        `INSERT INTO users (full_name, email, password_hash)
         VALUES (?, ?, ?)`,
        [fullName, email, hash]
      );

      const newUser = {
        id: result.insertId,
        full_name: fullName,
        email,
        role: 'CUSTOMER'
      };

      login(res, newUser);

      return res.status(201).json({
        user: userResponse(newUser),
        message: 'Account created.'
      });

    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        return res.status(409).json({
          message: 'Email already registered. Please sign in.'
        });
      }

      throw error;
    }

  } catch (error) {
    return next(error);
  }
});

// Login
router.post('/login', limiter, async (req, res, next) => {
  try {
    const body = req.body || {};

    const email =
      typeof body.email === 'string'
        ? body.email.trim().toLowerCase()
        : '';

    const password = body.password;

    if (!isValidEmail(email) || !isValidPassword(password)) {
      return res.status(400).json({
        message: 'Enter a valid email and password.'
      });
    }

    const [rows] = await pool.execute(
      `SELECT id, full_name, email, role, password_hash
       FROM users
       WHERE email = ?
       LIMIT 1`,
      [email]
    );

    if (
      !rows.length ||
      !(await bcrypt.compare(password, rows[0].password_hash))
    ) {
      return res.status(401).json({
        message: 'Invalid email or password.'
      });
    }

    login(res, rows[0]);

    return res.json({
      user: userResponse(rows[0]),
      message: 'Signed in.'
    });

  } catch (error) {
    return next(error);
  }
});

// Current authenticated user
router.get('/me', auth, async (req, res, next) => {
  try {
    const [rows] = await pool.execute(
      `SELECT id, full_name, email, role
       FROM users
       WHERE id = ?`,
      [req.user.id]
    );

    if (!rows.length) {
      return res.status(401).json({
        message: 'Account not found.'
      });
    }

    return res.json({
      user: userResponse(rows[0])
    });

  } catch (error) {
    return next(error);
  }
});

// Logout
router.post('/logout', (req, res) => {
  res.clearCookie('flight_session', cookieOptions());
  return res.json({ message: 'Signed out.' });
});

module.exports = router;
