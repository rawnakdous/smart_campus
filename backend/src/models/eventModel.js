const pool = require('../config/db');

function mapEvent(row) {
  return {
    id: row.id,
    title: row.title,
    description: row.description,
    location: row.location,
    start: new Date(row.start_at).toISOString(),
    end: new Date(row.end_at).toISOString(),
    imageUrl: row.image_url,
    isRegistered: Boolean(row.is_registered),
    notePhotoPath: row.note_photo_path,
  };
}

async function findAll(userId) {
  const [rows] = await pool.query(
    `SELECT e.*, er.id IS NOT NULL AS is_registered, er.note_photo_path
     FROM events e
     LEFT JOIN event_registrations er
       ON er.event_id = e.id AND er.user_id = ?
     ORDER BY e.start_at ASC`,
    [userId]
  );
  return rows.map(mapEvent);
}

async function findById(id, userId) {
  const [rows] = await pool.query(
    `SELECT e.*, er.id IS NOT NULL AS is_registered, er.note_photo_path
     FROM events e
     LEFT JOIN event_registrations er
       ON er.event_id = e.id AND er.user_id = ?
     WHERE e.id = ?
     LIMIT 1`,
    [userId, id]
  );
  return rows[0] ? mapEvent(rows[0]) : null;
}

async function create(payload, userId) {
  const [result] = await pool.query(
    `INSERT INTO events (title, description, location, start_at, end_at, image_url, created_by)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [payload.title, payload.description, payload.location, payload.start, payload.end, payload.imageUrl, userId]
  );
  return findById(result.insertId, userId);
}

async function update(id, payload, userId) {
  await pool.query(
    `UPDATE events
     SET title = ?, description = ?, location = ?, start_at = ?, end_at = ?, image_url = ?
     WHERE id = ?`,
    [payload.title, payload.description, payload.location, payload.start, payload.end, payload.imageUrl, id]
  );
  return findById(id, userId);
}

async function setRegistration({ eventId, userId, registered, notePhotoPath }) {
  if (registered) {
    await pool.query(
      `INSERT INTO event_registrations (event_id, user_id, note_photo_path)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE note_photo_path = VALUES(note_photo_path)`,
      [eventId, userId, notePhotoPath || null]
    );
  } else {
    await pool.query('DELETE FROM event_registrations WHERE event_id = ? AND user_id = ?', [eventId, userId]);
  }
  return findById(eventId, userId);
}

async function remove(id) {
  const [result] = await pool.query('DELETE FROM events WHERE id = ?', [id]);
  return result.affectedRows > 0;
}

module.exports = { create, findAll, findById, remove, setRegistration, update };
