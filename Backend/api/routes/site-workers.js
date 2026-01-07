const express = require('express');
const router = express.Router();

// รองรับทั้ง export แบบ default และแบบ { pool }
const db = require('../config/database');
const pool = db.pool || db;

// ✅ GET รายชื่อคนงานในไซต์
router.get('/:site_id', async (req, res) => {
  const { site_id } = req.params;
  console.log(`📌 GET /api/site-workers/${site_id}`);
  try {
    const sql = `
      SELECT sw.site_worker_id, sw.site_id, sw.worker_id,
             w.first_name, w.last_name, w.nickname, w.position, w.daily_wage,
             sw.role_on_site, sw.assigned_at, sw.end_date, sw.is_active
      FROM site_workers sw
      JOIN workers w ON sw.worker_id = w.worker_id
      WHERE sw.site_id = $1
      ORDER BY sw.assigned_at DESC;
    `;
    const { rows } = await pool.query(sql, [site_id]);
    res.json({ success: true, data: rows });
  } catch (err) {
    console.error('❌ GET site-workers error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ✅ POST เพิ่มคนงานเข้าไซต์
router.post('/', async (req, res) => {
  // ❗❗ [การแก้ไขสำคัญ] ตั้งค่า Flag เพื่อป้องกัน Log API_CUD ซ้ำซ้อน
  req._auditLogged = true;
    
  const { site_id, worker_id, role_on_site, assigned_date, daily_wage_override } = req.body;
  console.log(`➕ เพิ่ม worker ${worker_id} เข้า site ${site_id}`);
  try {
    const sql = `
      INSERT INTO site_workers (site_id, worker_id, role_on_site, assigned_at, daily_wage_override, is_active)
      VALUES ($1, $2, $3, $4, $5, true)
      RETURNING *;
    `;
    const { rows } = await pool.query(sql, [
      site_id,
      worker_id,
      role_on_site || null,
      assigned_date || new Date(),
      daily_wage_override || null
    ]);
    
    // Log Audit จะถูกบันทึกเป็น API_CUD (CREATE) โดย Fallback Logger
    
    res.status(201).json({ success: true, data: rows[0] });
  } catch (err) {
    console.error('❌ POST site-workers error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// DELETE ลบคนงานออกจากไซต์ (hard delete)
router.delete('/:site_worker_id', async (req, res) => {
  // ❗❗ [การแก้ไขสำคัญ] ตั้งค่า Flag เพื่อป้องกัน Log API_CUD ซ้ำซ้อน
  req._auditLogged = true;
    
  const { site_worker_id } = req.params;
  console.log(`🗑 ลบ site_worker_id: ${site_worker_id}`);
  try {
    const sql = `
      DELETE FROM site_workers
      WHERE site_worker_id = $1
      RETURNING *;
    `;
    const { rows } = await pool.query(sql, [site_worker_id]);

    if (!rows.length) {
      return res.status(404).json({ success: false, message: 'ไม่พบข้อมูลคนงานในไซต์' });
    }

    // Log Audit จะถูกบันทึกเป็น API_CUD (DELETE) โดย Fallback Logger
    
    res.json({ success: true, message: 'ลบออกจากไซต์แล้ว', data: rows[0] });
  } catch (err) {
    console.error('❌ DELETE site-workers error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});
module.exports = router;