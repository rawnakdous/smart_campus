const pool = require('../config/db');

function mapUser(row) {
  if (!row) return null;
  return {
    id: row.id,
    fullName: row.full_name,
    name: row.full_name,
    email: row.email,
    role: row.role,
    avatarUrl: row.avatar_url,
    createdAt: row.created_at,
  };
}

async function findByEmail(email) {
  const [rows] = await pool.query('SELECT * FROM users WHERE email = ? LIMIT 1', [email]);
  return rows[0] || null;
}

async function findById(id) {
  const [rows] = await pool.query('SELECT * FROM users WHERE id = ? LIMIT 1', [id]);
  return mapUser(rows[0]);
}

async function create({ fullName, email, passwordHash, avatarUrl }) {
  const [result] = await pool.query(
    `INSERT INTO users (full_name, email, password_hash, avatar_url)
     VALUES (?, ?, ?, ?)`,
    [fullName, email, passwordHash, avatarUrl]
  );
  return findById(result.insertId);
}

module.exports = { create, findByEmail, findById, mapUser };
