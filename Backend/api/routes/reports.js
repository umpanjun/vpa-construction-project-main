const express = require('express');
const router = express.Router();

// ✅ รองรับทั้ง export แบบ default และแบบ { pool }
const db = require('../config/database');
const pool = db.pool || db;
const reportController = require('../controllers/reportController');

router.get('/expense-summary', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT s.site_id, s.site_name, SUM(e.amount) AS total_expense
      FROM sites s
      LEFT JOIN expenses e ON s.site_id = e.site_id
      GROUP BY s.site_id
      ORDER BY total_expense DESC NULLS LAST
    `);
    res.json({ success: true, data: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: 'Error loading expense summary', error: error.message });
  }
});

router.get('/progress-summary', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT s.site_id, s.site_name, MAX(p.progress_percent) AS latest_progress, MAX(p.captured_at) AS last_updated
      FROM sites s
      LEFT JOIN progress_photos p ON s.site_id = p.site_id
      GROUP BY s.site_id
      ORDER BY last_updated DESC NULLS LAST
    `);
    res.json({ success: true, data: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: 'Error loading progress summary', error: error.message });
  }
});

router.get('/expense-type', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT expense_type, COUNT(*) AS count, SUM(amount) AS total
      FROM expenses
      GROUP BY expense_type
      ORDER BY total DESC
    `);
    res.json({ success: true, data: result.rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: 'Error loading expense type report', error: error.message });
  }
});

// Export endpoint for expense summary (Excel)
router.get('/expense-summary-export', reportController.exportExpenseSummary);

module.exports = router;