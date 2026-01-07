// Backend/api/routes/expenses.js
const express = require('express');
const router = express.Router();
const db = require('../config/database');
const pool = db.pool || db;
const verifyToken = require('../middleware/auth');
const { allowRoles } = require('../middleware/role');
const multer = require('multer');
const path = require('path');
const fs = require('fs'); // Import fs สำหรับ cleanup
const { logActivity } = require('../middleware/logActivity');

// config multer
const uploadDir = path.join(__dirname, "../uploads/receipts");
if (!fs.existsSync(uploadDir)) {
    fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + "-" + Math.round(Math.random() * 1e9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});
const upload = multer({ storage });

/**
 * GET /api/expenses/summary
 * ✅ แก้ปัญหา 404 โดยการใส่เส้นทางนี้กลับเข้าไป
 */
router.get('/summary', verifyToken, async (req, res) => {
  try {
    const { site_id, start_date, end_date } = req.query;
    if (!site_id) return res.status(400).json({ success: false, message: 'Missing site_id' });

    let conditions = [`site_id = $1`, `status = 'Approved'`];
    let params = [site_id];
    let i = 2;
    if (start_date) { conditions.push(`expense_date >= $${i++}`); params.push(start_date); }
    if (end_date) { conditions.push(`expense_date <= $${i++}`); params.push(end_date); }

    const { rows } = await pool.query(
      `SELECT expense_type, SUM(amount) AS total_amount
       FROM expenses
       WHERE ${conditions.join(" AND ")}
       GROUP BY expense_type
       ORDER BY total_amount DESC;`,
      params
    );

    res.json({ success: true, data: rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, error: error.message });
  }
});

/**
 * GET /api/expenses
 * ✅ เพิ่ม join users + sites เพื่อดึงชื่อผู้สร้าง/อนุมัติ
 */
router.get('/', verifyToken, async (req, res) => {
  try {
    const { site_id, status, start_date, end_date } = req.query;
    const cond = ['1=1'];
    const params = [];
    let i = 1;

    if (site_id) {
      cond.push(`e.site_id = $${i++}`);
      params.push(site_id);
    }

    if (status) {
      cond.push(`e.status = $${i++}`);
      params.push(status);
    } else {
      cond.push(`e.status = 'Approved'`);
    }

    if (start_date) {
      cond.push(`e.expense_date >= $${i++}`);
      params.push(start_date);
    }
    if (end_date) {
      cond.push(`e.expense_date <= $${i++}`);
      params.push(end_date);
    }

    const { rows } = await pool.query(
      `
      SELECT 
        e.*, 
        s.site_name, 
        u1.display_name AS requested_by_name,
        u1.role AS requested_by_role,
        u2.display_name AS approved_by_name,
        u2.role AS approved_by_role
      FROM expenses e
      LEFT JOIN sites s ON e.site_id = s.site_id
      LEFT JOIN users u1 ON e.requested_by = u1.user_id
      LEFT JOIN users u2 ON e.approved_by = u2.user_id
      WHERE ${cond.join(' AND ')}
      ORDER BY e.expense_date DESC, e.expense_id DESC
      `,
      params
    );

    res.json({ success: true, data: rows });
  } catch (error) {
    console.error("❌ Error fetching expenses:", error);
    res.status(500).json({ success: false, error: error.message });
  }
});

/**
 * ✅ GET /api/expenses/:id/logs
 */
router.get('/:id/logs', verifyToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { rows } = await pool.query(
      `SELECT l.*, u.display_name AS actor_name, u.role AS actor_role
       FROM activity_logs l
       LEFT JOIN users u ON l.user_id = u.user_id
       WHERE l.target_type = 'expense' AND l.target_id = $1
       ORDER BY l.created_at ASC`,
      [id]
    );

    res.json({ success: true, data: rows });
  } catch (error) {
    console.error("❌ Error fetching logs:", error);
    res.status(500).json({ success: false, error: error.message });
  }
});

/**
 * GET /api/expenses/:id
 */
router.get('/:id', verifyToken, async (req, res) => {
  try {
    const { rows } = await pool.query(`SELECT * FROM expenses WHERE expense_id=$1`, [req.params.id]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Not found' });
    res.json({ success: true, data: rows[0] });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, error: error.message });
  }
});

/**
 * POST /api/expenses (ส่งบิล/ค่าใช้จ่ายเข้าระบบ)
 */
router.post(
  '/',
  verifyToken,
  allowRoles('Secretary', 'admin', 'CEO', 'Foreman'),
  upload.single("receipt_image"),
  async (req, res) => {
    let fileCleanup = false;
    // ❗❗ [การแก้ไขสำคัญ] ตั้งค่า Flag เพื่อป้องกัน Log API_CUD ซ้ำซ้อน
    req._auditLogged = true; 
    
    try {
      const { site_id, expense_type, amount, expense_date, description, receipt_number, vendor_name } = req.body;
      const filePath = req.file ? `/uploads/receipts/${req.file.filename}` : null;

      if (req.file) fileCleanup = true;

      const result = await pool.query(
        `INSERT INTO expenses (
          site_id, expense_type, amount, expense_date, description,
          receipt_number, vendor_name, status, requested_by, created_at, updated_at, receipt_image
        ) VALUES ($1,$2,$3,$4,$5,$6,$7,'Pending',$8,NOW(),NOW(),$9)
        RETURNING *`,
        [site_id, expense_type, amount, expense_date, description, receipt_number, vendor_name, req.user.user_id, filePath]
      );

      const expense = result.rows[0];

      // บันทึก Log: ส่งข้อมูลบิลเข้าระบบ (Log ละเอียด)
      await logActivity({
        user_id: req.user.user_id,
        username: req.user.username,
        action: "CREATE",
        // ✅ ปรับ Subject ให้อ่านง่าย
        subject: `ส่งเบิกค่าใช้จ่าย: ${expense_type} (ยอดเงิน: ${Number(amount).toLocaleString()} บาท)`, 
        detail: `API: POST /api/expenses (ID: ${expense.expense_id})`,
        meta: {
          expenseId: expense.expense_id,
          expense_type,
          amount,
          site_id,
        }
      });
      
      if (fileCleanup && req.file) fileCleanup = false;

      res.json({ success: true, data: expense });
    } catch (error) {
      console.error(error);
      if (fileCleanup && req.file) fs.unlink(req.file.path, (err) => console.error("Error cleaning up file:", err));
      res.status(500).json({ success: false, error: error.message });
    }
  }
);

/**
 * PUT /api/expenses/:id/approve (อนุมัติบิล)
 */
router.put('/:id/approve', verifyToken, allowRoles('Secretary', 'admin', 'ceo'), async (req, res) => {
  // ❗❗ [การแก้ไขสำคัญ] ตั้งค่า Flag เพื่อป้องกัน Log API_CUD ซ้ำซ้อน
  req._auditLogged = true;

  try {
    const expenseId = req.params.id;
    const result = await pool.query(
      `UPDATE expenses
       SET status='Approved', approved_by=$1, approved_at=NOW(), updated_at=NOW()
       WHERE expense_id=$2 RETURNING *`,
      [req.user.user_id, expenseId]
    );

    if (!result.rows.length) return res.status(404).json({ success: false, message: 'Not found' });

    const expense = result.rows[0];
    
    // บันทึก Log: อนุมัติบิล (Log ละเอียด)
    await logActivity({
      user_id: req.user.user_id,
      username: req.user.username,
      action: "UPDATE",
      // ✅ ปรับ Subject ให้อ่านง่าย (แสดงชื่อรายการ แทน ID ล้วนๆ)
      subject: `อนุมัติรายการ: ${expense.expense_type} (ยอดเงิน: ${Number(expense.amount).toLocaleString()} บาท)`, 
      detail: `API: PUT /api/expenses/${expenseId}/approve (ID: ${expenseId})`,
      meta: {
        expenseId,
        status: 'Approved'
      }
    });

    res.json({ success: true, data: expense });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, error: error.message });
  }
});

/**
 * PUT /api/expenses/:id/reject (ปฏิเสธบิล)
 */
router.put('/:id/reject', verifyToken, allowRoles('Secretary', 'admin', 'ceo'), async (req, res) => {
  // ❗❗ [การแก้ไขสำคัญ] ตั้งค่า Flag เพื่อป้องกัน Log API_CUD ซ้ำซ้อน
  req._auditLogged = true;
  
  try {
    const expenseId = req.params.id;
    const { reason } = req.body;
    const result = await pool.query(
      `UPDATE expenses
       SET status='Rejected', rejection_reason=$1, approved_by=$2, approved_at=NOW(), updated_at=NOW()
       WHERE expense_id=$3 RETURNING *`,
      [reason || null, req.user.user_id, expenseId]
    );

    if (!result.rows.length) return res.status(404).json({ success: false, message: 'Not found' });

    const expense = result.rows[0];
    
    // บันทึก Log: ปฏิเสธบิล (Log ละเอียด)
    await logActivity({
      user_id: req.user.user_id,
      username: req.user.username,
      action: "UPDATE",
      // ✅ ปรับ Subject ให้อ่านง่าย
      subject: `ปฏิเสธรายการ: ${expense.expense_type} (เหตุผล: ${reason || 'ไม่ระบุ'})`, 
      detail: `API: PUT /api/expenses/${expenseId}/reject`,
      meta: {
        expenseId,
        status: 'Rejected',
        reason
      }
    });

    res.json({ success: true, data: expense });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, error: error.message });
  }
});

// ✅ Static route สำหรับโหลดไฟล์
router.use("/uploads/receipts", express.static("api/uploads/receipts"));

module.exports = router;