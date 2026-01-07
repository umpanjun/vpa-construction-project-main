// backend/routes/audits.js
const express = require('express');
const router = express.Router();
const db = require('../config/database');
const pool = db.pool || db;
const verifyToken = require('../middleware/auth');

// GET /api/audit
// Query params: page, limit, search, action (csv), user (csv), browser, start, end
router.get('/', verifyToken, async (req, res) => {
  try {
    const {
      page = 1,
      limit = 20,
      search,
      action,
      user,
      browser,
      start,
      end,
      sort = 'created_at',
      order = 'desc',
    } = req.query;

    const pageNum = Math.max(1, parseInt(page, 10) || 1);
    const perPage = Math.min(200, parseInt(limit, 10) || 20);
    const offset = (pageNum - 1) * perPage;

    let where = [];
    const params = [];
    let idx = 1;

    // search on subject / detail / username
    if (search) {
      where.push(`(subject ILIKE $${idx} OR detail ILIKE $${idx} OR username ILIKE $${idx})`);
      params.push(`%${search}%`);
      idx++;
    }

    if (action) {
      // allow csv: action=CREATE,UPDATE
      const actions = action.split(',').map(a => a.trim()).filter(Boolean);
      if (actions.length) {
        const placeholders = actions.map(() => `$${idx++}`).join(',');
        where.push(`action IN (${placeholders})`);
        params.push(...actions);
      }
    }

    if (user) {
      const users = user.split(',').map(u => u.trim()).filter(Boolean);
      if (users.length) {
        const placeholders = users.map(() => `$${idx++}`).join(',');
        where.push(`user_id IN (${placeholders})`);
        params.push(...users);
      }
    }

    if (browser) {
      where.push(`browser = $${idx++}`);
      params.push(browser);
    }

    if (start) {
      where.push(`created_at >= $${idx++}`);
      params.push(start);
    }
    if (end) {
      where.push(`created_at <= $${idx++}`);
      params.push(end);
    }

    const whereSQL = where.length ? `WHERE ${where.join(' AND ')}` : '';

    // total count
    const countQ = `SELECT COUNT(*) AS total FROM audit_logs ${whereSQL}`;
    const countRes = await pool.query(countQ, params);
    const total = parseInt(countRes.rows[0].total, 10) || 0;
    const totalPages = Math.ceil(total / perPage) || 1;

    // fetch page
    const allowedSortFields = ['created_at', 'action', 'user_id'];
    const sortField = allowedSortFields.includes(sort) ? sort : 'created_at';
    const sortOrder = order.toLowerCase() === 'asc' ? 'ASC' : 'DESC';

    const dataQ = `
      SELECT log_id, user_id, username, display_name, action, subject, detail, metadata, ip, user_agent, browser, created_at
      FROM audit_logs
      ${whereSQL}
      ORDER BY ${sortField} ${sortOrder}
      LIMIT $${idx++} OFFSET $${idx++}
    `;
    params.push(perPage, offset);

    const dataRes = await pool.query(dataQ, params);
    res.json({
      success: true,
      data: dataRes.rows,
      pagination: {
        page: pageNum,
        limit: perPage,
        total,
        totalPages,
      },
    });
  } catch (err) {
    console.error("GET /api/audit error:", err);
    res.status(500).json({ success: false, message: 'Failed to fetch audit logs', error: err.message });
  }
});

module.exports = router;
