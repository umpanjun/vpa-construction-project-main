// /api/middleware/auditLogger.js
const { logActivity } = require("./logActivity");

/**
 * Audit Logger Middleware
 * - บันทึกเฉพาะ action ที่มีการเปลี่ยนแปลงข้อมูลจริง (CUD)
 * - ตัด GET / OPTIONS ออกทั้งหมด
 * - ป้องกัน log ซ้ำ ถ้า controller บันทึกเองแล้ว
 */
module.exports = function auditLogger(req, res, next) {

  // ----------------------------------------------------
  // 1. อนุญาตเฉพาะ Method ที่ควร Audit จริง ๆ
  // ----------------------------------------------------
  const AUDIT_METHODS = ["POST", "PUT", "PATCH", "DELETE"];

  if (!AUDIT_METHODS.includes(req.method)) {
    // ❌ GET / OPTIONS / HEAD → ไม่ audit
    return next();
  }

  // ----------------------------------------------------
  // 2. Hook หลัง response เสร็จ
  // ----------------------------------------------------
  res.on("finish", () => {

    // ❌ ถ้า controller บันทึก audit เองแล้ว → ไม่ซ้ำ
    if (req._auditLogged) return;

    // ❌ ถ้า request fail (4xx / 5xx) → ไม่ audit
    if (res.statusCode >= 400) return;

    const user = req.user || {};

    // ----------------------------------------------------
    // 3. Fallback audit (กรณี controller ไม่ได้ log เอง)
    // ----------------------------------------------------
    logActivity({
      user_id: user.user_id || null,
      username: user.username || "unknown",
      action: "API_CUD", // action กลางสำหรับ CUD จาก API
      subject: `${req.method} ${req.originalUrl}`,
      meta: {
        status: res.statusCode,
        ip: req.ip,
        user_agent: req.headers["user-agent"]
      }
    });
  });

  next();
};
