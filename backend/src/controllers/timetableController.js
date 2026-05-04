const timetable = require('../models/timetableModel');

function readPayload(body) {
  return {
    course: String(body.course || '').trim(),
    room: String(body.room || '').trim(),
    start: body.start,
    end: body.end,
    lecturer: String(body.lecturer || '').trim(),
  };
}

function validate(payload) {
  return payload.course && payload.room && payload.start && payload.end && payload.lecturer;
}

async function list(req, res) {
  res.json(await timetable.findAll());
}

async function show(req, res) {
  const item = await timetable.findById(req.params.id);
  if (!item) return res.status(404).json({ message: 'Timetable item not found.' });
  return res.json(item);
}

async function create(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) {
    return res.status(400).json({ message: 'Course, room, start, end, and lecturer are required.' });
  }
  return res.status(201).json(await timetable.create(payload, req.user.id));
}

async function update(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) {
    return res.status(400).json({ message: 'Course, room, start, end, and lecturer are required.' });
  }
  const item = await timetable.update(req.params.id, payload);
  if (!item) return res.status(404).json({ message: 'Timetable item not found.' });
  return res.json(item);
}

async function remove(req, res) {
  const deleted = await timetable.remove(req.params.id);
  if (!deleted) return res.status(404).json({ message: 'Timetable item not found.' });
  return res.status(204).send();
}

module.exports = { create, list, remove, show, update };
