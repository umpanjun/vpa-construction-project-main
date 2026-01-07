const pool = require("../../db"); // ⚠️ หมายเหตุ: ปรับ path นี้ตามโครงสร้างจริงบน Server (ดูคำอธิบายด้านล่าง)
const ExcelJS = require("exceljs");

exports.exportExpenseSummary = async (req, res) => {
  try {
    const { site_id, start_date, end_date } = req.query;

    let query = `
      SELECT 
        e.expense_date, 
        e.description, 
        e.amount, 
        e.expense_type, 
        s.site_name, 
        u.username as requester
      FROM expenses e
      JOIN sites s ON e.site_id = s.site_id
      LEFT JOIN users u ON e.user_id = u.user_id
      WHERE e.status = 'APPROVED'
    `;

    const queryParams = [];
    let paramIndex = 1;

    if (site_id && site_id !== "all" && site_id !== "undefined") {
      query += ` AND e.site_id = $${paramIndex}`;
      queryParams.push(site_id);
      paramIndex++;
    }

    if (start_date && start_date !== "undefined") {
      query += ` AND e.expense_date >= $${paramIndex}`;
      queryParams.push(start_date);
      paramIndex++;
    }

    if (end_date && end_date !== "undefined") {
      query += ` AND e.expense_date <= $${paramIndex}`;
      queryParams.push(end_date);
      paramIndex++;
    }

    query += ` ORDER BY e.expense_date DESC`;

    const result = await pool.query(query, queryParams);
    const expenses = result.rows;

    const workbook = new ExcelJS.Workbook();
    const worksheet = workbook.addWorksheet("Expense Summary");

    worksheet.columns = [
      { header: "วันที่", key: "date", width: 15 },
      { header: "ไซต์งาน", key: "site", width: 20 },
      { header: "รายการ", key: "description", width: 30 },
      { header: "ประเภท", key: "type", width: 15 },
      { header: "ผู้เบิก", key: "requester", width: 15 },
      { header: "จำนวนเงิน", key: "amount", width: 15 },
    ];
    
    worksheet.getRow(1).font = { bold: true };

    const TYPE_LABEL = {
      Materials: "ค่าวัสดุก่อสร้าง",
      Labor: "ค่าแรงคนงาน",
      Equipment: "ค่าเช่าอุปกรณ์",
      Transportation: "ค่าขนส่ง",
      Utilities: "ค่าสาธารณูปโภค",
      Other: "อื่นๆ",
    };

    let totalAmount = 0;
    expenses.forEach((row) => {
      worksheet.addRow({
        date: new Date(row.expense_date).toLocaleDateString("th-TH"),
        site: row.site_name,
        description: row.description,
        type: TYPE_LABEL[row.expense_type] || row.expense_type,
        requester: row.requester || "-",
        amount: Number(row.amount),
      });
      totalAmount += Number(row.amount);
    });

    worksheet.addRow({});
    const totalRow = worksheet.addRow({ description: "รวมสุทธิ", amount: totalAmount });
    totalRow.font = { bold: true, color: { argb: 'FF0000' } };

    res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
    res.setHeader("Content-Disposition", `attachment; filename=Expense_Summary_${Date.now()}.xlsx`);

    await workbook.xlsx.write(res);
    res.end();

  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Export Error" });
  }
};
