const { Pool } = require("pg");

const pool = new Pool({
  host: process.env.DB_HOST || "localhost",
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || "vpa_construction",
  user: process.env.DB_USER || "admin",
  password: process.env.DB_PASSWORD || "28714ef2afae5e27be13bf7f1a00e58095e91f68976b41b22d02ecca08ecfe5c",
});

async function testConnection() {
  try {
    const res = await pool.query("SELECT NOW()");
    console.log(`✅ Database connected successfully at ${res.rows[0].now}`);
  } catch (err) {
    console.error("❌ Database connection failed", err);
  }
}

module.exports = { pool, testConnection };
