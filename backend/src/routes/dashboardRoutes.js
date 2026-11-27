
const express = require("express");
const router = express.Router();

const {
  getDashboardData,
} = require("../controllers/dashboardController");

// GET: Fetch complete dashboard data
router.get("/", getDashboardData);

module.exports = router;
