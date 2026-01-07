const express = require("express");
const router = express.Router();
// ✅ ต้องถอยกลับ 1 ชั้น (..) ไปหา controllers
const reportController = require("../controllers/reportController");

// Endpoint: /api/reports/expense-summary-export
router.get("/expense-summary-export", reportController.exportExpenseSummary);

module.exports = router;