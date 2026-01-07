// Backend/api/routes/workers.js
const express = require('express');
const router = express.Router();

const db = require('../config/database');
const pool = db.pool || db;

// ✅ 1. ต้อง Import verifyToken เพื่อให้รู้จัก req.user
const verifyToken = require('../middleware/auth'); 

// ✅ 2. Import Log Activity
const { logActivity } = require('../middleware/logActivity');

/**
 * GET /api/workers
 * ดึงรายการพนักงานทั้งหมด (เฉพาะ Active)
 */
router.get('/', verifyToken, async (req, res) => {
  try {
    const { rows } = await pool.query(`
      SELECT
        w.worker_id,
        w.employee_code,
        w.first_name,
        w.last_name,
        w.phone,
        w.position,
        COALESCE(ARRAY_REMOVE(ARRAY_AGG(s.site_name), NULL), '{}') AS assigned_sites,
        w.created_at,
        w.updated_at,
        w.status
      FROM workers w
      LEFT JOIN site_workers sw ON w.worker_id = sw.worker_id
      LEFT JOIN sites s ON sw.site_id = s.site_id
      WHERE w.status = 'Active'
      GROUP BY w.worker_id
      ORDER BY w.worker_id;
    `);

    res.json({ success: true, count: rows.length, data: rows });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to fetch workers', error: error.message });
  }
});

/**
 * GET /api/workers/:id
 */
router.get('/:id', verifyToken, async (req, res) => {
  const { id } = req.params;
  try {
    const { rows } = await pool.query(
      `SELECT * FROM workers WHERE worker_id = $1 AND status = 'Active'`,
      [id]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'Worker not found' });
    res.json({ success: true, data: rows[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to fetch worker', error: error.message });
  }
});

/**
 * POST /api/workers
 * เพิ่มพนักงานใหม่
 */
router.post('/', verifyToken, async (req, res) => {
  // ✅ ป้องกัน Log อัตโนมัติทำงานซ้ำ
  req._auditLogged = true;
  
  try {
    const { first_name, last_name, phone, position } = req.body;

    const idResult = await pool.query('SELECT MAX(worker_id) AS max_id FROM workers');
    const nextId = (idResult.rows[0].max_id || 0) + 1;
    const employee_code = `EMP${String(nextId).padStart(3, '0')}`;

    const insertResult = await pool.query(
      `INSERT INTO workers (employee_code, first_name, last_name, phone, position, status)
       VALUES ($1, $2, $3, $4, $5, 'Active')
       RETURNING *`,
      [employee_code, first_name, last_name, phone, position]
    );

    const newWorker = insertResult.rows[0];
    
    // ✅ Log: แบบ Human Readable
    if (req.user) {
        await logActivity({
            user_id: req.user.user_id,
            username: req.user.username,
            action: 'CREATE',
            // 🚨 แก้ไข: ตัด (EMP...) ออก เหลือแค่ชื่อ-นามสกุล
            subject: `เพิ่มพนักงาน: ${newWorker.first_name} ${newWorker.last_name}`, 
            detail: `รหัสพนักงาน: ${newWorker.employee_code}, ตำแหน่ง: ${position}`, 
            meta: { workerId: newWorker.worker_id, employeeCode: newWorker.employee_code }
        });
    }

    res.status(201).json({ success: true, message: 'Worker created successfully', data: newWorker });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: 'Failed to create worker', error: error.message });
  }
});

/**
 * PUT /api/workers/:id
 * แก้ไขข้อมูลพนักงาน
 */
router.put('/:id', verifyToken, async (req, res) => {
  // ✅ ป้องกัน Log อัตโนมัติทำงานซ้ำ
  req._auditLogged = true;

  const { id } = req.params;
  const fields = req.body;

  const allowedFields = [
    "employee_code", "first_name", "last_name", "nickname",
    "phone", "emergency_contact", "national_id", "address",
    "position", "daily_wage", "skill_level", "status",
    "hire_date", "termination_date", "notes"
  ];

  const updateData = {};
  allowedFields.forEach((f) => {
    if (fields[f] !== undefined) updateData[f] = fields[f];
  });

  if (Object.keys(updateData).length === 0) {
    return res.status(400).json({ success: false, message: 'No valid fields to update' });
  }

  try {
    // ดึงข้อมูลเก่ามาเก็บไว้ก่อน update (เพื่อเอาชื่อไปใส่ใน Log)
    const oldWorkerResult = await pool.query(`SELECT first_name, last_name, employee_code FROM workers WHERE worker_id = $1`, [id]);
    const oldWorker = oldWorkerResult.rows[0];

    const setClause = Object.keys(updateData)
      .map((key, i) => `${key} = $${i + 1}`)
      .join(', ');

    const values = Object.values(updateData);
    values.push(id);

    await pool.query(
      `UPDATE workers SET ${setClause}, updated_at = NOW() WHERE worker_id = $${values.length}`,
      values
    );

    // ✅ Log: แบบ Human Readable
    if (req.user && oldWorker) {
        const updatedFields = Object.keys(updateData).join(', ');
        
        await logActivity({
            user_id: req.user.user_id,
            username: req.user.username,
            action: 'UPDATE',
            // Subject: แก้ไขข้อมูลพนักงาน: สมชาย ใจดี
            subject: `แก้ไขข้อมูลพนักงาน: ${oldWorker.first_name} ${oldWorker.last_name}`, 
            detail: `แก้ไขข้อมูล: ${updatedFields}`, 
            meta: { workerId: id, fieldsUpdated: Object.keys(updateData) }
        });
    }

    res.json({ success: true, message: 'Worker updated successfully' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: 'Update failed' });
  }
});

/**
 * DELETE /api/workers/:id
 * Soft delete
 */
router.delete('/:id', verifyToken, async (req, res) => {
  // ✅ ป้องกัน Log อัตโนมัติทำงานซ้ำ
  req._auditLogged = true;

  const { id } = req.params;
  try {
    const oldWorkerResult = await pool.query(`SELECT first_name, last_name, employee_code FROM workers WHERE worker_id = $1`, [id]);
    const oldWorker = oldWorkerResult.rows[0];

    const result = await pool.query(
      `UPDATE workers SET status = 'Inactive', updated_at = NOW() WHERE worker_id = $1 RETURNING worker_id, status`,
      [id]
    );
    if (!result.rows.length) return res.status(404).json({ success: false, message: 'Worker not found' });
    
    // ✅ Log: แบบ Human Readable
    if (req.user && oldWorker) {
        await logActivity({
            user_id: req.user.user_id,
            username: req.user.username,
            action: 'DELETE',
            // Subject: ปิดใช้งานพนักงาน: สมชาย ใจดี
            subject: `ลบพนักงาน: ${oldWorker.first_name} ${oldWorker.last_name}`,
            detail: `สถานะเปลี่ยนเป็น Inactive (รหัส: ${oldWorker.employee_code})`, 
            meta: { workerId: id, status: 'Inactive' }
        });
    }

    res.json({ success: true, message: 'Worker set to Inactive', data: result.rows[0] });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Failed to delete worker', error: error.message });
  }
});

module.exports = router;