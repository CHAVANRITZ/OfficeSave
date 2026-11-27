
const SensorData = require("../models/SensorData");
const Settings = require("../models/Settings");
const LightLog = require("../models/LightLog");

// Receive sensor readings and control the light
const addSensorData = async (req, res) => {
  try {
    const { motionDetected, lightIntensity } = req.body;

    // Validate sensor readings
    if (
      typeof motionDetected !== "boolean" ||
      typeof lightIntensity !== "number" ||
      !Number.isFinite(lightIntensity) ||
      lightIntensity < 0
    ) {
      return res.status(400).json({
        message: "Valid motionDetected and lightIntensity are required",
      });
    }

    // Get current project settings
    let settings = await Settings.findOne();

    if (!settings) {
      settings = await Settings.create({});
    }

    let finalLightStatus;

    // MANUAL MODE
    if (settings.mode === "MANUAL") {
      finalLightStatus = settings.manualLightStatus;
    }

    // AUTO MODE
    else {
      const isDark =
        lightIntensity < settings.darknessThreshold;

      if (!isDark) {
        finalLightStatus = false;
      } else if (motionDetected) {
        finalLightStatus = true;
      } else {
        // Check for recent motion in AUTO mode
        const lastMotion = await SensorData.findOne({
          motionDetected: true,
          mode: "AUTO",
          createdAt: {
            $gte: new Date(
              Date.now() -
                settings.autoOffDelaySeconds * 1000
            ),
          },
        }).sort({ createdAt: -1 });

        finalLightStatus = Boolean(lastMotion);
      }
    }

    // Save sensor readings
    const sensorData = await SensorData.create({
      motionDetected,
      lightIntensity,
      lightStatus: finalLightStatus,
      mode: settings.mode,
    });

    // Track light ON/OFF transitions
    const openLightLog = await LightLog.findOne({
      turnedOffAt: null,
    }).sort({ turnedOnAt: -1 });

    const currentTime = new Date();

    // Light turned ON
    if (finalLightStatus && !openLightLog) {
      await LightLog.create({
        turnedOnAt: currentTime,
      });
    }

    // Light turned OFF
    else if (!finalLightStatus && openLightLog) {
      const durationSeconds = Math.max(
        0,
        Math.floor(
          (currentTime - openLightLog.turnedOnAt) / 1000
        )
      );

      openLightLog.turnedOffAt = currentTime;
      openLightLog.durationSeconds = durationSeconds;

      await openLightLog.save();
    }

    res.status(201).json({
      message: "Sensor data saved successfully",
      data: sensorData,
    });
  } catch (error) {
    res.status(500).json({
      message: "Failed to process sensor data",
      error: error.message,
    });
  }
};

// Get latest sensor reading
const getLatestSensorData = async (req, res) => {
  try {
    const sensorData = await SensorData.findOne().sort({
      createdAt: -1,
    });

    if (!sensorData) {
      return res.status(404).json({
        message: "No sensor data available",
      });
    }

    res.status(200).json({
      data: sensorData,
    });
  } catch (error) {
    res.status(500).json({
      message: "Failed to fetch sensor data",
      error: error.message,
    });
  }
};

module.exports = {
  addSensorData,
  getLatestSensorData,
};
