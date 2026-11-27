
const express = require("express");
const router = express.Router();

const {
  addSensorData,
  getLatestSensorData,
} = require("../controllers/sensorController");

// POST: Save sensor readings
router.post("/", addSensorData);

// GET: Fetch latest sensor reading
router.get("/latest", getLatestSensorData);

module.exports = router;
