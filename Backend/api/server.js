require("dotenv").config();
const express = require("express");
const cors = require("cors");
const path = require("path");
const fs = require("fs");
const cookieParser = require("cookie-parser");
const swaggerUi = require("swagger-ui-express");
const YAML = require("yamljs");

// 🟢 Middleware
const verifyToken = require("./middleware/auth");
const auditLogger = require("./middleware/auditLogger"); 

// 🟢 Database
const { pool, testConnection } = require("./config/database");

// 🟢 Express app
const app = express();
const PORT = process.env.PORT || 3000;

// ---------------------------------------------------------
// Global Middlewares
// ---------------------------------------------------------
app.use(cors({ origin: true, credentials: true }));
app.use(express.json({ limit: "20mb" }));
app.use(express.urlencoded({ extended: true, limit: "20mb" }));
app.use(cookieParser());

// Static file hosting
app.use("/uploads", express.static(path.join(__dirname, "uploads"), {
    setHeaders: (res) => res.set("Cache-Control", "no-store"),
}));

// Swagger
const swaggerFile = path.join(__dirname, "docs", "openapi.yaml");
if (fs.existsSync(swaggerFile)) {
  const swaggerDocument = YAML.load(swaggerFile);
  app.use("/api-docs", swaggerUi.serve, swaggerUi.setup(swaggerDocument));
}

// Database connection check
testConnection();

// ---------------------------------------------------------
// Routes
// ---------------------------------------------------------

// Public Routes
app.use("/api/auth", require("./routes/auth"));

// Protected Routes (ต้องมี Token)
app.use("/api", verifyToken, auditLogger); 

// Business APIs
app.use("/api/dashboard", require("./routes/dashboard"));
app.use("/api/users", require("./routes/users"));
app.use("/api/sites", require("./routes/sites"));
app.use("/api/workers", require("./routes/workers"));
app.use("/api/expenses", require("./routes/expenses"));
app.use("/api/site-workers", require("./routes/site-workers"));
app.use("/api/upload", require("./routes/upload")); 

// ✅ Report Route (ต้องตรงกับไฟล์ reportRoutes.js)
app.use("/api/reports", require("./routes/reportRoutes")); 

// ✅ Audit Log Route (ใส่ทั้ง 2 แบบกันเหนียว)
app.use("/api/audit", require("./routes/audits"));
app.use("/api/audits", require("./routes/audits"));

// ---------------------------------------------------------
// System Routes
// ---------------------------------------------------------
app.get("/api/health", async (_req, res) => {
  try {
    const { rows } = await pool.query("SELECT NOW()");
    res.json({ status: "healthy", database: "connected", timestamp: rows[0].now });
  } catch (error) {
    res.status(500).json({ status: "error", message: error.message });
  }
});

// Production Frontend Support
if (process.env.NODE_ENV === "production") {
  const frontendPath = path.join(__dirname, "../../web-app/dist");
  if (fs.existsSync(frontendPath)) {
    app.use(express.static(frontendPath));
    app.get("*", (_req, res) => res.sendFile(path.join(frontendPath, "index.html")));
  }
}

// 404 & Error Handling
app.use("*", (req, res) => {
  res.status(404).json({ message: "Route not found", path: req.originalUrl });
});

app.use((err, req, res, _next) => {
  console.error("Error occurred:", err.stack);
  res.status(500).json({ message: err.message || "Internal server error" });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`🚀 VPA API running on port ${PORT}`);
});