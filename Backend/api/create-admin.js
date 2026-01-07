const bcrypt = require('bcrypt');
const { Pool } = require('pg');

const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'vpa_construction',
  user: 'admin',
  password: 'admin'
});

async function createAdminUser() {
  try {
    // Hash password
    const hashedPassword = await bcrypt.hash('admin', 10);
    
    // Check if admin exists (without specifying column)
    const existingUser = await pool.query(
      'SELECT * FROM users WHERE username = $1',
      ['admin']
    );

    if (existingUser.rows.length > 0) {
      console.log('Admin user already exists, updating password...');
      await pool.query(
        'UPDATE users SET password_hash = $1 WHERE username = $2',
        [hashedPassword, 'admin']
      );
    } else {
      console.log('Creating new admin user...');
      await pool.query(
        'INSERT INTO users (username, password_hash, role, first_name, last_name, email) VALUES ($1, $2, $3, $4, $5, $6)',
        ['admin', hashedPassword, 'admin', 'Admin', 'User', 'admin@vpa.com']
      );
    }
    
    console.log('✅ Admin user created/updated successfully!');
    
    await pool.end();
  } catch (error) {
    console.error('❌ Error:', error.message);
    console.log('🔍 Checking table structure...');
    
    try {
      const tableInfo = await pool.query(`
        SELECT column_name, data_type 
        FROM information_schema.columns 
        WHERE table_name = 'users'
      `);
      console.log('Users table columns:', tableInfo.rows);
    } catch (e) {
      console.log('Users table may not exist');
    }
    
    await pool.end();
  }
}

createAdminUser();