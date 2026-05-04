const events = require('../models/eventModel');

function readPayload(body) {
  return {
    title: String(body.title || '').trim(),
    description: String(body.description || '').trim(),
    location: String(body.location || '').trim(),
    start: body.start,
    end: body.end,
    imageUrl: String(body.imageUrl || '').trim(),
  };
}

function validate(payload) {
  return payload.title && payload.description && payload.location && payload.start && payload.end && payload.imageUrl;
}

async function list(req, res) {
  res.json(await events.findAll(req.user.id));
}

async function show(req, res) {
  const item = await events.findById(req.params.id, req.user.id);
  if (!item) return res.status(404).json({ message: 'Event not found.' });
  return res.json(item);
}

async function create(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) return res.status(400).json({ message: 'All event fields are required.' });
  return res.status(201).json(await events.create(payload, req.user.id));
}

async function update(req, res) {
  const payload = readPayload(req.body);
  if (!validate(payload)) return res.status(400).json({ message: 'All event fields are required.' });
  const item = await events.update(req.params.id, payload, req.user.id);
  if (!item) return res.status(404).json({ message: 'Event not found.' });
  return res.json(item);
}

async function setRegistration(req, res) {
  const item = await events.setRegistration({
    eventId: req.params.id,
    userId: req.user.id,
    registered: Boolean(req.body.registered),
    notePhotoPath: req.body.notePhotoPath,
  });
  if (!item) return res.status(404).json({ message: 'Event not found.' });
  return res.json(item);
}

async function remove(req, res) {
  const deleted = await events.remove(req.params.id);
  if (!deleted) return res.status(404).json({ message: 'Event not found.' });
  return res.status(204).send();
}

module.exports = { create, list, remove, setRegistration, show, update };
