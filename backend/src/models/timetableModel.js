const pool = require('../config/db');

function mapTimetableItem(row) {
  return {
    id: row.id,
    course: row.course,
    room: row.room,
    start: new Date(row.start_at).toISOString(),
    end: new Date(row.end_at).toISOString(),
    lecturer: row.lecturer,
  };
}

async function findAll() {
  const [rows] = await pool.query('SELECT * FROM timetable_items ORDER BY start_at ASC');
  return rows.map(mapTimetableItem);
}

async function findById(id) {
  const [rows] = await pool.query('SELECT * FROM timetable_items WHERE id = ? LIMIT 1', [id]);
  return rows[0] ? mapTimetableItem(rows[0]) : null;
}

async function create(payload, userId) {
  const [result] = await pool.query(
    `INSERT INTO timetable_items (course, room, start_at, end_at, lecturer, created_by)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [payload.course, payload.room, payload.start, payload.end, payload.lecturer, userId]
  );
  return findById(result.insertId);
}

async function update(id, payload) {
  await pool.query(
    `UPDATE timetable_items
     SET course = ?, room = ?, start_at = ?, end_at = ?, lecturer = ?
     WHERE id = ?`,
    [payload.course, payload.room, payload.start, payload.end, payload.lecturer, id]
  );
  return findById(id);
}

async function remove(id) {
  const [result] = await pool.query('DELETE FROM timetable_items WHERE id = ?', [id]);
  return result.affectedRows > 0;
}

module.exports = { create, findAll, findById, remove, update };
