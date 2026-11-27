
const SensorData = require("../models/SensorData");
const Settings = require("../models/Settings");

// Get all information required by the dashboard
const getDashboardData = async (req, res) => {
  try {
    // Fetch latest sensor reading and project settings
    const [latestSensorData, settings] = await Promise.all([
      SensorData.findOne().sort({ createdAt: -1 }),
      Settings.findOne(),
    ]);

    // Use default values if no settings exist
    const currentSettings = settings || {
      lightWattage: 20,
      darknessThreshold: 2000,
      autoOffDelaySeconds: 60,
      mode: "AUTO",
      manualLightStatus: false,
    };

    // Determine current light status
    const currentLightStatus =
      currentSettings.mode === "MANUAL"
        ? currentSettings.manualLightStatus
        : latestSensorData?.lightStatus ?? false;

    res.status(200).json({
      message: "Dashboard data fetched successfully",

      data: {
        lightStatus: currentLightStatus,

        mode: currentSettings.mode,

        motionDetected:
          latestSensorData?.motionDetected ?? false,

        lightIntensity:
          latestSensorData?.lightIntensity ?? null,

        lastUpdated:
          latestSensorData?.createdAt ?? null,

        settings: {
          lightWattage: currentSettings.lightWattage,
          darknessThreshold: currentSettings.darknessThreshold,
          autoOffDelaySeconds:
            currentSettings.autoOffDelaySeconds,
          manualLightStatus:
            currentSettings.manualLightStatus,
        },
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
