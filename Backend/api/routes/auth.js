const express = require("express");
const jwt = require("jsonwebtoken");
const bcrypt = require("bcryptjs");
const { pool } = require("../config/database");

const router = express.Router();

// ✅ นำเข้าฟังก์ชัน logActivity จาก middleware (ตรวจสอบ path ให้ตรงกับเครื่องคุณ)
const { logActivity } = require("../middleware/logActivity");

// POST /api/auth/register
router.post("/register", async (req, res) => {
  const { username, email, password, role, first_name, last_name } = req.body;

  try {
    // เช็คว่า user/email ซ้ำหรือยัง
    const exist = await pool.query(
      "SELECT user_id FROM users WHERE username = $1 OR email = $2",
      [username, email]
    );
    if (exist.rows.length > 0) {
      return res.status(400).json({ message: "Username or email already exists" });
    }

    // hash password
    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    // insert user
    const result = await pool.query(
      `INSERT INTO users (username, email, password_hash, role, first_name, last_name, created_at, is_active)
       VALUES ($1, $2, $3, $4, $5, $6, NOW(), true)
       RETURNING user_id, username, email, role, first_name, last_name`,
      [username, email, passwordHash, role, first_name, last_name]
    );

    const user = result.rows[0];

    res.status(201).json({
      message: "User registered successfully",
      user
    });
  } catch (err) {
    console.error("Register error:", err);
    res.status(500).json({ message: err.message });
  }
});

// POST /api/auth/login
router.post("/login", async (req, res) => {
  const { username, password } = req.body;
  console.log(`🔑 Login attempt: ${username}`);

  try {
    const result = await pool.query(
      `SELECT user_id, username, display_name, first_name, last_name, email, role, password_hash
       FROM users
       WHERE username = $1`,
      [username]
    );

    if (!result.rows.length) {
      console.warn(`❌ Username not found: ${username}`);
      return res.status(401).json({ message: "Invalid username or password" });
    }

    const user = result.rows[0];
    if (!user.password_hash) {
      console.error(`⚠️ User ${username} has no password_hash in DB`);
      return res.status(500).json({ message: "User password not set" });
    }

    const validPass = await bcrypt.compare(password, user.password_hash);
    if (!validPass) {
      console.warn(`❌ Wrong password for: ${username}`);
      return res.status(401).json({ message: "Invalid username or password" });
    }

    // ✅ บันทึกกิจกรรม LOGIN เมื่อตรวจสอบรหัสผ่านถูกต้อง
    await logActivity({
      user_id: user.user_id,
      username: user.username,
      action: "LOGIN",                   // ประเภทกิจกรรม
      subject: "เข้าสู่ระบบ",              // หัวข้อที่จะแสดงในหน้า Audit Log
      detail: `ผู้ใช้งาน ${user.username} เข้าสู่ระบบสำเร็จ`,
      meta: { 
        ip: req.ip, 
        user_agent: req.headers["user-agent"] 
      }
    });

    const token = jwt.sign(
      {
        user_id: user.user_id,
        username: user.username,
        role: user.role,
      },
      process.env.JWT_SECRET || "your_jwt_secret",
      { expiresIn: "1h" }
    );

    delete user.password_hash; // ไม่ส่ง hash กลับ

    console.log(`✅ User ${username} logged in successfully`);

    // ตั้ง cookie HTTP-only
    res.cookie("token", token, {
      httpOnly: true,
      secure: process.env.USE_HTTPS === "true",   
      sameSite: process.env.USE_HTTPS === "true" ? "none" : "lax",
      maxAge: 60 * 60 * 1000
    });

    res.json({ token, user });
  } catch (err) {
    console.error("Login error:", err);
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;