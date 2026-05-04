const announcements = require('../models/announcementModel');
const events = require('../models/eventModel');
const timetable = require('../models/timetableModel');

async function bundle(req, res) {
  const [announcementItems, eventItems, timetableItems] = await Promise.all([
    announcements.findAll(),
    events.findAll(req.user.id),
    timetable.findAll(),
  ]);

  return res.json({
    announcements: announcementItems,
    events: eventItems,
    timetable: timetableItems,
    fetchedAt: new Date().toISOString(),
  });
}

module.exports = { bundle };
