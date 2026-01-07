require("dotenv").config();

const { Pool } = require("pg");

const pool = new Pool({
  host: process.env.DB_HOST,
  port: 5432,
  user: "admin",
  password: "28714ef2afae5e27be13bf7f1a00e58095e91f68976b41b22d02ecca08ecfe5c",
  database: "vpa_construction"
});



module.exports = pool;
