const { pool } = require('../config/database');

class Site {
  /**
   * ดึงรายการไซต์ที่ยัง active เท่านั้น
   */
  static async getAll() {
    const result = await pool.query(`
      SELECT * FROM sites
      WHERE is_active = true
      ORDER BY site_id DESC
    `);
    return result.rows;
  }

  /**
   * ดึงไซต์ตาม ID (รวมทั้งที่ inactive ด้วย)
   */
  static async getById(id) {
    const result = await pool.query(`
      SELECT * FROM sites
      WHERE site_id = $1
    `, [id]);
    return result.rows[0];
  }

  /**
   * สร้างไซต์ใหม่
   */
  static async create(data) {
    const { site_name, location, status } = data;
    const result = await pool.query(`
      INSERT INTO sites (site_name, location, status, is_active)
      VALUES ($1, $2, $3, true)
      RETURNING *
    `, [site_name, location, status]);
    return result.rows[0];
  }

  /**
   * อัปเดตไซต์ตาม ID
   */
  static async update(id, data) {
    const { site_name, location, status } = data;
    const result = await pool.query(`
      UPDATE sites
      SET site_name = $1,
          location = $2,
          status = $3,
          updated_at = CURRENT_TIMESTAMP
      WHERE site_id = $4
      RETURNING *
    `, [site_name, location, status, id]);
    return result.rows[0];
  }

  /**
   * Soft delete – ปิดการใช้งานไซต์แทนการลบจริง
   */
  static async delete(id) {
    const result = await pool.query(`
      UPDATE sites
      SET is_active = false,
          updated_at = CURRENT_TIMESTAMP
      WHERE site_id = $1
      RETURNING *
    `, [id]);
    return result.rows[0];
  }
}

module.exports = Site;
const { pool } = require('../config/database');

class Site {
  /**
   * ดึงรายการไซต์ที่ยัง active เท่านั้น
   */
  static async getAll() {
    const result = await pool.query(`
      SELECT * FROM sites
      WHERE is_active = true
      ORDER BY site_id DESC
    `);
    return result.rows;
  }

  /**
   * ดึงไซต์ตาม ID (รวมทั้งที่ inactive ด้วย)
   */
  static async getById(id) {
    const result = await pool.query(`
      SELECT * FROM sites
      WHERE site_id = $1
    `, [id]);
    return result.rows[0];
  }

  /**
   * สร้างไซต์ใหม่
   */
  static async create(data) {
    const { site_name, location, status } = data;
    const result = await pool.query(`
      INSERT INTO sites (site_name, location, status, is_active)
      VALUES ($1, $2, $3, true)
      RETURNING *
    `, [site_name, location, status]);
    return result.rows[0];
  }

  /**
   * อัปเดตไซต์ตาม ID
   */
  static async update(id, data) {
    const { site_name, location, status } = data;
    const result = await pool.query(`
      UPDATE sites
      SET site_name = $1,
          location = $2,
          status = $3,
          updated_at = CURRENT_TIMESTAMP
      WHERE site_id = $4
      RETURNING *
    `, [site_name, location, status, id]);
    return result.rows[0];
  }

  /**
   * Soft delete – ปิดการใช้งานไซต์แทนการลบจริง
   */
  static async delete(id) {
    const result = await pool.query(`
      UPDATE sites
      SET is_active = false,
          updated_at = CURRENT_TIMESTAMP
      WHERE site_id = $1
      RETURNING *
    `, [id]);
    return result.rows[0];
  }
}

module.exports = Site;
