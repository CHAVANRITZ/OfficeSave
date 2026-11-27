
const express = require("express");
const router = express.Router();

const {
  getEnergyConsumption,
} = require("../controllers/energyController");

// GET: Fetch energy consumption
router.get("/", getEnergyConsumption);

module.exports = router;
