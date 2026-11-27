
const express = require("express");
const cors = require("cors");

const sensorRoutes = require("./routes/sensorRoutes");
const settingsRoutes = require("./routes/settingsRoutes");
const dashboardRoutes = require("./routes/dashboardRoutes");
const energyRoutes = require("./routes/energyRoutes");

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// API Routes
app.use("/api/sensors", sensorRoutes);
app.use("/api/settings", settingsRoutes);
app.use("/api/dashboard", dashboardRoutes);
app.use("/api/energy", energyRoutes);

// Test route
app.get("/", (req, res) => {
  res.json({
    message: "OfficeSave IoT API is running!",
    status: "success",
  });
});

module.exports = app;
