const pool = require('../config/db');

function mapAnnouncement(row) {
  return {
    id: row.id,
    title: row.title,
    body: row.body,
    category: row.category,
    isPinned: Boolean(row.is_pinned),
    createdAt: new Date(row.created_at).toISOString(),
  };
}

async function findAll() {
  const [rows] = await pool.query(
    `SELECT * FROM announcements
     ORDER BY is_pinned DESC, created_at DESC`
  );
  return rows.map(mapAnnouncement);
}

async function findById(id) {
  const [rows] = await pool.query('SELECT * FROM announcements WHERE id = ? LIMIT 1', [id]);
  return rows[0] ? mapAnnouncement(rows[0]) : null;
}

async function create(payload, userId) {
  const [result] = await pool.query(
    `INSERT INTO announcements (title, body, category, is_pinned, created_by)
     VALUES (?, ?, ?, ?, ?)`,
    [payload.title, payload.body, payload.category || 'General', Boolean(payload.isPinned), userId]
  );
  return findById(result.insertId);
}

async function update(id, payload) {
  await pool.query(
    `UPDATE announcements
     SET title = ?, body = ?, category = ?, is_pinned = ?
     WHERE id = ?`,
    [payload.title, payload.body, payload.category || 'General', Boolean(payload.isPinned), id]
  );
  return findById(id);
}

async function setPinned(id, isPinned) {
  await pool.query('UPDATE announcements SET is_pinned = ? WHERE id = ?', [Boolean(isPinned), id]);
  return findById(id);
}

async function remove(id) {
  const [result] = await pool.query('DELETE FROM announcements WHERE id = ?', [id]);
  return result.affectedRows > 0;
}

module.exports = { create, findAll, findById, remove, setPinned, update };
