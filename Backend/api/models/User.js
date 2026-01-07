const { pool } = require('../config/database');
const bcrypt = require('bcryptjs');

class User {
  // ✅ ดึงผู้ใช้ทั้งหมด
  static async getAll(filters = {}) {
    const { role, isActive = true, page = 1, limit = 10 } = filters;
    let query = `
      SELECT user_id, username, email, phone, role, display_name, 
             is_active, created_at, updated_at, last_login
      FROM users
      WHERE 1=1
    `;
    const params = [];
    let i = 1;

    if (role) {
      query += ` AND role = $${i++}`;
      params.push(role);
    }

    if (isActive !== null) {
      query += ` AND is_active = $${i++}`;
      params.push(isActive);
    }

    const offset = (page - 1) * limit;
    query += ` ORDER BY user_id DESC LIMIT $${i++} OFFSET $${i++}`;
    params.push(limit, offset);

    const result = await pool.query(query, params);
    return result.rows;
  }

  // ✅ ดึงผู้ใช้ตาม ID
  static async getById(userId) {
    const result = await pool.query(`
      SELECT user_id, username, email, phone, role, display_name,
             is_active, created_at, updated_at, last_login
      FROM users 
      WHERE user_id = $1
    `, [userId]);

    return result.rows[0] || null;
  }

  // ✅ สร้างผู้ใช้ใหม่
  static async create(data) {
    const { username, password, email, phone, role, display_name } = data;
    const password_hash = await bcrypt.hash(password, 10);

    const result = await pool.query(`
      INSERT INTO users (username, password_hash, email, phone, role, display_name)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING user_id, username, email, phone, role, display_name, is_active, created_at
    `, [username, password_hash, email, phone, role, display_name]);

    return result.rows[0];
  }

  // ✅ แก้ไขผู้ใช้
  static async update(userId, data) {
    const { email, phone, display_name, is_active } = data;

    const result = await pool.query(`
      UPDATE users 
      SET email = $1, phone = $2, display_name = $3, is_active = $4, updated_at = CURRENT_TIMESTAMP
      WHERE user_id = $5
      RETURNING user_id, username, email, phone, role, display_name, is_active, updated_at
    `, [email, phone, display_name, is_active, userId]);

    return result.rows[0] || null;
  }

  // ✅ ลบผู้ใช้แบบ Soft Delete
  static async delete(userId) {
    const result = await pool.query(`
      UPDATE users 
      SET is_active = false, updated_at = CURRENT_TIMESTAMP
      WHERE user_id = $1
      RETURNING user_id, username, is_active
    `, [userId]);

    return result.rows[0] || null;
  }

  // ✅ ตรวจสอบ Login
  static async authenticate(username, password) {
    const result = await pool.query(`
      SELECT user_id, username, password_hash, email, phone, role, display_name, is_active
      FROM users 
      WHERE username = $1 AND is_active = true
    `, [username]);

    if (result.rows.length === 0) return null;

    const user = result.rows[0];
    const isValid = await bcrypt.compare(password, user.password_hash);
    if (!isValid) return null;

    await pool.query(`UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE user_id = $1`, [user.user_id]);

    delete user.password_hash;
    return user;
  }
}

module.exports = User;
