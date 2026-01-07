// routes/sites.js
const express = require("express");
const router = express.Router();
const path = require("path");
const fs = require("fs");
const multer = require("multer");

const { pool } = require("../config/database");
const verifyToken = require("../middleware/auth");
const { allowRoles } = require("../middleware/role");
const { logActivity } = require("../middleware/logActivity"); 

/** ---------------------------
 * Upload config
 * --------------------------- */
const uploadDir = path.join(process.cwd(), "uploads", "sites");
fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, uploadDir),
  filename: (_, file, cb) => {
    const ts = Date.now();
    const ext = path.extname(file.originalname || "");
    cb(null, `site_${ts}${ext}`);
  },
});
const upload = multer({
  storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
});

/** ---------------------------
 * Helpers
 * --------------------------- */
const STATUS_ENUM = new Set([
  "Planning",
  "In Progress",
  "Completed",
  "On Hold",
  "Cancelled",
  "Deleted",
]);

const toNullable = (v) =>
  v === undefined || v === null || String(v).trim() === "" ? null : v;

const parseNum = (v) =>
  v === "" || v === null || v === undefined ? null : Number(v);

const isDateYYYYMMDD = (s) => /^\d{4}-\d{2}-\d{2}$/.test(String(s || ""));

const normDate = (s) => {
  const v = toNullable(s);
  if (!v) return null;
  const str = String(v);
  if (isDateYYYYMMDD(str)) return str;
  const d = new Date(str);
  if (isNaN(d.getTime())) return null;
  return d.toISOString().slice(0, 10);
};

// =================================================================
// GET ROUTES (ไม่มีการเปลี่ยนแปลงข้อมูล จึงไม่บันทึก Log)
// =================================================================

/** ---------------------------
 * GET /api/sites
 * --------------------------- */
router.get("/", verifyToken, async (_req, res) => {
  try {
    const sql = `
      SELECT site_id, site_name, site_address, start_date, end_date,
             description, status, budget, map_link, latitude, longitude,
             image_url, created_by, created_at, updated_at
      FROM sites
      ORDER BY site_id;
    `;
    const { rows } = await pool.query(sql);
    res.json({ success: true, data: rows });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: err.message });
  }
});

/** ---------------------------
 * GET /api/sites/:id
 * --------------------------- */
router.get("/:id", verifyToken, async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM sites WHERE site_id = $1`,
      [req.params.id]
    );
    if (!rows.length)
      return res.status(404).json({ success: false, message: "ไม่พบข้อมูลไซต์" });

    res.json({ success: true, data: rows[0] });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: err.message });
  }
});

/** ---------------------------
 * GET latest progress
 * --------------------------- */
router.get("/:id/progress", verifyToken, async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT overall, structure, electrical, plumbing, image_url, created_at
       FROM site_progress_updates
       WHERE site_id = $1
       ORDER BY created_at DESC
       LIMIT 1`,
      [req.params.id]
    );

    if (!rows.length) {
      return res.json({
        success: true,
        data: { overall: 0, breakdown: {}, last_updated: null },
      });
    }

    const latest = rows[0];
    res.json({
      success: true,
      data: {
        overall: latest.overall,
        breakdown: {
          structure: latest.structure,
          electrical: latest.electrical,
          plumbing: latest.plumbing,
        },
        last_updated: latest.created_at,
        image_url: latest.image_url,
      },
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// =================================================================
// POST / PUT / DELETE ROUTES (มีการเปลี่ยนแปลงข้อมูล จึงต้องบันทึก Log)
// =================================================================


/** ---------------------------
 * POST /api/sites/:id/progress (อัปเดตความคืบหน้า)
 * --------------------------- */
router.post(
  "/:id/progress",
  verifyToken,
  allowRoles("staff", "foreman", "secretary", "admin", "ceo"),
  async (req, res) => {
    // ❗❗ ตำแหน่งที่แนะนำ: ตั้งค่าก่อน try/catch
    req._auditLogged = true; 
    
    try {
      const siteId = req.params.id;

      // 🚨 NEW: ดึงชื่อไซต์งานมาก่อน Log
      const siteResult = await pool.query(
          `SELECT site_name FROM sites WHERE site_id = $1`, 
          [siteId]
      );
      const siteName = siteResult.rows.length ? siteResult.rows[0].site_name : `[ไม่พบชื่อไซต์ ID: ${siteId}]`;

      const {
        overall,
        structure,
        electrical,
        plumbing,
        image_url // frontend ส่งมาตรงนี้
      } = req.body;

      const normalizedOverall = parseNum(overall);
      const normalizedStructure = parseNum(structure);
      const normalizedElectrical = parseNum(electrical);
      const normalizedPlumbing = parseNum(plumbing);

      const finalImageUrl = toNullable(image_url);

      // INSERT progress log
      await pool.query(
        `INSERT INTO site_progress_updates
         (site_id, overall, structure, electrical, plumbing, image_url, updated_by)
         VALUES ($1,$2,$3,$4,$5,$6,$7)`,
        [
          siteId,
          normalizedOverall,
          normalizedStructure,
          normalizedElectrical,
          normalizedPlumbing,
          finalImageUrl,
          req.user.user_id,
        ]
      );
      
      const updateDetails = [];
      if (finalImageUrl) updateDetails.push("อัปโหลดรูปภาพไซต์งาน");
      if (normalizedOverall !== null) updateDetails.push(`ความคืบหน้ารวม ${normalizedOverall}%`);

      // 🚨 การแก้ไข Subject: ใช้ชื่อไซต์แทน ID
      const logSubject = `อัปเดตความคืบหน้าไซต์งาน: ${siteName} (${updateDetails.join(', ') || 'ไม่มีรายละเอียดเพิ่มเติม'})`;

      // บันทึก Log: อัปเดตความคืบหน้า
      logActivity({
        user_id: req.user.user_id,
        username: req.user.username,
        action: 'UPDATE',
        subject: logSubject, 
        detail: `API: POST /api/sites/${siteId}/progress`,
        meta: { siteId, updateDetails: updateDetails.join(', ') }
      });
      
      // Update site image if provided
      if (finalImageUrl) {
        await pool.query(
          `UPDATE sites 
           SET image_url = $1, updated_at = NOW()
           WHERE site_id = $2`,
          [finalImageUrl, siteId]
        );
      }

      res.json({ success: true, message: "อัปเดทความคืบหน้าเรียบร้อย" });
    } catch (err) {
      console.error("Progress update error:", err);
      res.status(500).json({ success: false, error: err.message });
    }
  }
);

/** ---------------------------
 * POST /api/sites (สร้างไซต์งาน)
 * --------------------------- */
router.post(
  "/",
  verifyToken,
  allowRoles("admin", "ceo"),
  upload.single("image"),
  async (req, res) => {
    let fileCleanup = false;
    // ❗❗ ตำแหน่งที่แนะนำ: ตั้งค่าก่อน try/catch
    req._auditLogged = true;
    
    try {
      const {
        site_name,
        site_address,
        start_date,
        end_date,
        description,
        status,
        budget,
        map_link,
        latitude,
        longitude,
        image_url,
      } = req.body;

      const startDate = normDate(start_date);
      const endDate = normDate(end_date);

      const imgPath = req.file
        ? `/uploads/sites/${req.file.filename}`
        : toNullable(image_url);
      
      if(req.file) fileCleanup = true; // เตรียมลบไฟล์ถ้ามี error

      const sql = `
        INSERT INTO sites (
          site_name, site_address, start_date, end_date, description, status,
          budget, map_link, latitude, longitude, image_url,
          created_by, created_at, updated_at
        ) VALUES (
          $1,$2,$3::date,$4::date,$5,$6,
          $7,$8,$9,$10,$11,
          $12,NOW(),NOW()
        ) RETURNING *;
      `;

      const values = [
        site_name,
        site_address,
        startDate,
        endDate,
        toNullable(description),
        status,
        parseNum(budget),
        toNullable(map_link),
        parseNum(latitude),
        parseNum(longitude),
        imgPath,
        req.user.user_id,
      ];

      const { rows } = await pool.query(sql, values);
      const newSite = rows[0];
      
      // 🚨 การแก้ไข Subject: ใช้ชื่อไซต์อย่างเดียว
      const logSubject = `เพิ่มรายละเอียดไซต์งานใหม่: ${newSite.site_name}`;

      // บันทึก Log: สร้างไซต์งาน
      logActivity({
        user_id: req.user.user_id,
        username: req.user.username,
        action: 'CREATE',
        subject: logSubject, 
        detail: `API: POST /api/sites`,
        meta: { siteId: newSite.site_id, siteName: newSite.site_name }
      });
      
      res.json({ success: true, data: newSite });
    } catch (err) {
      console.error("Create site error:", err?.stack || err);
      if (fileCleanup && req.file) fs.unlinkSync(req.file.path);
      res.status(500).json({ success: false, error: err.message });
    }
  }
);

/** ---------------------------
 * PUT /api/sites/:id (แก้ไขรายละเอียดไซต์งาน)
 * --------------------------- */
router.put(
  "/:id",
  verifyToken,
  allowRoles("admin", "ceo"),
  upload.single("image"),
  async (req, res) => {
    let fileCleanup = false;
    // ❗❗ ตำแหน่งที่แนะนำ: ตั้งค่าก่อน try/catch
    req._auditLogged = true;
    
    try {
      const siteId = req.params.id;
      const {
        site_name,
        site_address,
        start_date,
        end_date,
        description,
        status,
        budget,
        map_link,
        latitude,
        longitude,
        image_url,
      } = req.body;

      const newImagePath = req.file
        ? `/uploads/sites/${req.file.filename}`
        : toNullable(image_url);
      
      if(req.file) fileCleanup = true; // เตรียมลบไฟล์ถ้ามี error

      const sql = `
        UPDATE sites SET
          site_name=$1,
          site_address=$2,
          start_date=$3::date,
          end_date=$4::date,
          description=$5,
          status=$6,
          budget=$7,
          map_link=$8,
          latitude=$9,
          longitude=$10,
          image_url=$11,
          updated_at=NOW()
        WHERE site_id=$12
        RETURNING *;
      `;

      const values = [
        site_name,
        site_address,
        normDate(start_date),
        normDate(end_date),
        toNullable(description),
        status,
        parseNum(budget),
        toNullable(map_link),
        parseNum(latitude),
        parseNum(longitude),
        newImagePath,
        siteId,
      ];

      const { rows } = await pool.query(sql, values);

      if (!rows.length)
        return res.status(404).json({ success: false, message: "ไม่พบข้อมูลไซต์" });

      const updatedSite = rows[0];
      
      // 🚨 การแก้ไข Subject: ใช้ชื่อไซต์อย่างเดียว
      const logSubject = `แก้ไขรายละเอียดไซต์งาน: ${updatedSite.site_name}`;

      // บันทึก Log: แก้ไขไซต์งาน
      logActivity({
        user_id: req.user.user_id,
        username: req.user.username,
        action: 'UPDATE',
        subject: logSubject, 
        detail: `API: PUT /api/sites/${siteId}`,
        meta: { siteId: siteId, siteName: updatedSite.site_name }
      });
      
      res.json({ success: true, data: updatedSite });
    } catch (err) {
      console.error("Update site error:", err);
      if (fileCleanup && req.file) fs.unlinkSync(req.file.path);
      res.status(500).json({ success: false, error: err.message });
    }
  }
);

/** ---------------------------
 * DELETE /api/sites/:id (ลบไซต์งาน)
 * --------------------------- */
router.delete("/:id", verifyToken, allowRoles("admin", "ceo"), async (req, res) => {
  // ❗❗ ตำแหน่งที่แนะนำ: ตั้งค่าก่อน try/catch
  req._auditLogged = true;
  
  try {
    const siteId = req.params.id;
    const { rows } = await pool.query(
      `DELETE FROM sites WHERE site_id=$1 RETURNING *`,
      [siteId]
    );
    if (!rows.length)
      return res.status(404).json({ success: false, message: "ไม่พบข้อมูลไซต์" });

    const deletedSite = rows[0];

    // 🚨 การแก้ไข Subject: ใช้ชื่อไซต์อย่างเดียว
    const logSubject = `ลบไซต์งานออกจากระบบ: ${deletedSite.site_name}`;

    // บันทึก Log: ลบไซต์งาน
    logActivity({
        user_id: req.user.user_id,
        username: req.user.username,
        action: 'DELETE',
        subject: logSubject, 
        detail: `API: DELETE /api/sites/${siteId}`,
        meta: { siteId: siteId, siteName: deletedSite.site_name }
    });
    
    res.json({ success: true, message: "ลบไซต์งานสำเร็จ" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, error: err.message });
  }
});

module.exports = router;