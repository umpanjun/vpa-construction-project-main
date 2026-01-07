// models/Expense.js
const { pool } = require('../config/database');

class Expense {
  static async getAll({ site_id, limit }) {
    let sql = `
      SELECT e.*, s.site_name, u.display_name AS requested_by_name
      FROM expenses e
      LEFT JOIN sites s ON e.site_id = s.site_id
      LEFT JOIN users u ON e.requested_by = u.user_id
    `;
    const params = [];

    if (site_id) {
      params.push(site_id);
      sql += ` WHERE e.site_id = $${params.length}`;
    }

    sql += ` ORDER BY e.expense_date DESC`;

    if (limit) {
      params.push(Number(limit));
      sql += ` LIMIT $${params.length}`;
    }

    const result = await pool.query(sql, params);
    return result.rows;
  }

  static async getById(id) {
    const result = await pool.query(`SELECT * FROM expenses WHERE expense_id = $1`, [id]);
    return result.rows[0];
  }

  static async create(data) {
    const { site_id, amount, expense_type, expense_date, requested_by } = data;
    const result = await pool.query(`
      INSERT INTO expenses (site_id, amount, expense_type, expense_date, requested_by)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING *
    `, [site_id, amount, expense_type, expense_date, requested_by]);
    return result.rows[0];
  }

  static async getSummaryBySiteId(siteId) {
    const result = await pool.query(`
      SELECT expense_type, SUM(amount) AS total_amount
      FROM expenses
      WHERE site_id = $1
      GROUP BY expense_type
    `, [siteId]);
    return result.rows;
  }

  static async getTotalBySiteId(siteId) {
    const result = await pool.query(`
      SELECT COALESCE(SUM(amount),0) AS total_amount
      FROM expenses
      WHERE site_id = $1
    `, [siteId]);
    return result.rows[0].total_amount || 0;
  }
  static async getSummaryBySiteId(siteId) {
  const result = await pool.query(`
    SELECT expense_type, SUM(amount) AS total_amount
    FROM expenses
    WHERE site_id = $1
    GROUP BY expense_type
  `, [siteId]);
  return result.rows;
}

static async getBySiteId(siteId) {
  const result = await pool.query(`
    SELECT e.*, s.site_name, u.display_name AS requested_by_name
    FROM expenses e
    LEFT JOIN sites s ON e.site_id = s.site_id
    LEFT JOIN users u ON e.requested_by = u.user_id
    WHERE e.site_id = $1
    ORDER BY e.expense_date DESC
  `, [siteId]);
  return result.rows;
}
}

module.exports = Expense;
