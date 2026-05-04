const express = require('express');
const controller = require('../controllers/campusController');
const asyncHandler = require('../middleware/asyncHandler');
const requireAuth = require('../middleware/auth');

const router = express.Router();

router.get('/', requireAuth, asyncHandler(controller.bundle));

module.exports = router;
