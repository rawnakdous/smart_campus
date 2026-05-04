const announcements = require('../models/announcementModel');

function readPayload(body) {
  return {
    title: String(body.title || '').trim(),
    body: String(body.body || '').trim(),
    category: String(body.category || 'General').trim(),
    isPinned: Boolean(body.isPinned),
  };
}

function validate(payload) {
  return payload.title && payload.body && payload.category;
}

async function list(req, res) {
  res.json(await announcements.findAll());
}

async function show(req, res) {
  const item = await announcements.findById(req.params.id);
  if (!item) return res.status(404).json({ message: 'Announcement not found.' });
  return res.json(item);
}

async function create(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) {
    return res.status(400).json({ message: 'Title, body, and category are required.' });
  }
  return res.status(201).json(await announcements.create(payload, req.user.id));
}

async function update(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) {
    return res.status(400).json({ message: 'Title, body, and category are required.' });
  }
  const item = await announcements.update(req.params.id, payload);
  if (!item) return res.status(404).json({ message: 'Announcement not found.' });
  return res.json(item);
}

async function setPinned(req, res) {
  const item = await announcements.setPinned(req.params.id, Boolean(req.body.isPinned));
  if (!item) return res.status(404).json({ message: 'Announcement not found.' });
  return res.json(item);
}

async function remove(req, res) {
  const deleted = await announcements.remove(req.params.id);
  if (!deleted) return res.status(404).json({ message: 'Announcement not found.' });
  return res.status(204).send();
}

module.exports = { create, list, remove, setPinned, show, update };
