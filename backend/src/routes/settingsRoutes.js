
const express = require("express");
const router = express.Router();

const {
  getSettings,
  updateSettings,
} = require("../controllers/settingsController");

// GET: Fetch project settings
router.get("/", getSettings);

// PUT: Update project settings
router.put("/", updateSettings);

module.exports = router;
