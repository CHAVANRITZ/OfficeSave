
const SensorData = require("../models/SensorData");
const Settings = require("../models/Settings");

// Get complete dashboard data
const getDashboardData = async (req, res) => {
  try {
    // Fetch latest sensor reading
    const latestSensor = await SensorData.findOne().sort({
      createdAt: -1,
    });

    // Fetch project settings
    let settings = await Settings.findOne();

    if (!settings) {
      settings = await Settings.create({});
    }

    // Calculate current light status
    // MANUAL mode follows the manual switch.
    // AUTO mode follows the latest sensor calculation.
    const currentLightStatus =
      settings.mode === "MANUAL"
        ? settings.manualLightStatus
        : latestSensor
          ? latestSensor.lightStatus
          : false;

    res.status(200).json({
      data: {
        lightStatus: currentLightStatus,

        motionDetected: latestSensor
          ? latestSensor.motionDetected
          : false,

        lightIntensity: latestSensor
          ? latestSensor.lightIntensity
          : null,

        mode: settings.mode,

        manualLightStatus: settings.manualLightStatus,

        settings: {
          lightWattage: settings.lightWattage,
          darknessThreshold: settings.darknessThreshold,
          autoOffDelaySeconds: settings.autoOffDelaySeconds,
        },

        lastUpdated: latestSensor
          ? latestSensor.createdAt
          : null,
      },
    });
  } catch (error) {
    res.status(500).json({
      message: "Failed to fetch dashboard data",
      error: error.message,
    });
  }
};

module.exports = {
  getDashboardData,
};
