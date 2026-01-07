const express = require("express");
const router = express.Router();
const { pool } = require("../config/database");

const verifyToken = require("../middleware/auth");

router.get("/", verifyToken, async (req, res) => {
  try {
    console.log("👤 req.user =", req.user);
    if (!req.user || !req.user.user_id) {
      return res.status(401).json({ message: "Unauthorized" });
    }

    const userId = req.user.user_id;

    // 1. ดึงข้อมูลผู้ใช้ (ไม่มีการเปลี่ยนแปลง)
    const userResult = await pool.query(
      `SELECT user_id, username, display_name, first_name, last_name, email, role
       FROM users
       WHERE user_id = $1`,
      [userId]
    );

    // 2. ดึงข้อมูลไซต์งานทั้งหมด พร้อมคำนวณ Summary (Workers & Expenses)
    // ใช้ LEFT JOIN เพื่อให้ดึงข้อมูล Site ได้ แม้ไม่มี Workers/Expenses
    const sitesResult = await pool.query(
      `
      SELECT 
        s.site_id, 
        s.site_name, 
        s.description, 
        s.status, 
        s.budget, 
        s.site_address,
        s.start_date, 
        s.end_date, 
        s.image_url, 
        s.map_link,
        
        -- ✅ นับจำนวน Workers ที่ Active ในไซต์นี้
        COUNT(DISTINCT sw.worker_id) AS total_workers,

        -- ✅ คำนวณยอดรวมค่าใช้จ่ายที่ 'Approved' แล้ว
        COALESCE(SUM(CASE WHEN e.status = 'Approved' THEN e.amount ELSE 0 END), 0) AS total_approved_expenses
      
      FROM sites s
      LEFT JOIN site_workers sw ON s.site_id = sw.site_id
      LEFT JOIN expenses e ON s.site_id = e.site_id
      
      WHERE s.status != 'Cancelled'
      
      GROUP BY s.site_id
      ORDER BY s.site_id;
      `
    );

    // 3. (ลบการดึง workers และ expenses แบบเต็มออกทั้งหมด)

    res.json({
      user: userResult.rows[0],
      sites: sitesResult.rows,
      // ❌ ไม่ต้องส่ง workers, expenses แบบเต็ม
    });

  } catch (err) {
    console.error("❌ Dashboard error:", err);
    res.status(500).json({
      message: "Internal server error",
      error: err.message
    });
  }
});

module.exports = router;