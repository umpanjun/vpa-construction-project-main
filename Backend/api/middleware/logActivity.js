const { pool } = require("../config/database");
const fs = require("fs");
const path = require("path");

// -------------------------------
// Main logging function (Revised to include 'detail')
// -------------------------------
/**
 * บันทึกกิจกรรมของผู้ใช้งานลงในตาราง audit_logs
 * @param {object} logData
 * @param {number} logData.user_id - ID ผู้ใช้งาน
 * @param {string} logData.username - Username
 * @param {string} logData.action - ประเภทการกระทำ (CREATE, UPDATE, DELETE, LOGIN, etc.)
 * @param {string} logData.subject - เส้นทาง API (เช่น POST /api/sites)
 * @param {string} [logData.detail=null] - รายละเอียดกิจกรรมที่มนุษย์อ่านเข้าใจง่าย (สำคัญมาก)
 * @param {object} [logData.meta={}] - ข้อมูล Metadata อื่นๆ เช่น IP, User Agent
 */
async function logActivity({ 
    user_id = null, 
    username = null, 
    action = "", 
    subject = "", 
    detail = null, 
    meta = {} 
}) {
  try {
    const sql = `
      INSERT INTO audit_logs (user_id, username, action, subject, detail, metadata, created_at)
      VALUES ($1, $2, $3, $4, $5, $6, NOW())
    `;
    const params = [user_id, username, action, subject, detail, JSON.stringify(meta)];

    await pool.query(sql, params);
    return true;

  } catch (err) {
    console.error("logActivity DB error:", err.message);

    // Write fallback to file (ยังคงเดิม)
    try {
      const file = path.join(__dirname, "..", "logs", "audit-fallback.log");
      fs.mkdirSync(path.dirname(file), { recursive: true });
      fs.appendFileSync(
        file,
        `${new Date().toISOString()} | ${username} | ${action} | ${subject} | ${JSON.stringify(meta)}\n`
      );
    } catch (e) {
      console.error("logActivity file error:", e.message);
    }

    return false;
  }
}

// -------------------------------
// Module exports
// -------------------------------
// ให้ export แค่ logActivity เพื่อป้องกันการดักจับทุก API call โดยไม่ตั้งใจ
module.exports.logActivity = logActivity;