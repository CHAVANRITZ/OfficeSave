
const Settings = require("../models/Settings");

// Get project settings
const getSettings = async (req, res) => {
  try {
    let settings = await Settings.findOne();

    if (!settings) {
      settings = await Settings.create({});
    }

    res.status(200).json({
      data: settings,
    });
  } catch (error) {
    res.status(500).json({
      message: "Failed to fetch settings",
      error: error.message,
    });
  }
};

// Update project settings
const updateSettings = async (req, res) => {
  try {
const {
  lightWattage,
  darknessThreshold,
  autoOffDelaySeconds,
  mode,
  manualLightStatus,
  electricityRate,
} = req.body;

    // Validate operating mode
    if (
      mode !== undefined &&
      !["AUTO", "MANUAL"].includes(mode)
    ) {
      return res.status(400).json({
        message: "Mode must be AUTO or MANUAL",
      });
    }

    // Validate manual light command
    if (
      manualLightStatus !== undefined &&
      typeof manualLightStatus !== "boolean"
    ) {
      return res.status(400).json({
        message: "manualLightStatus must be a boolean",
      });
    }

    let settings = await Settings.findOne();

    if (!settings) {
      settings = await Settings.create({});
    }

    if (lightWattage !== undefined) {
      settings.lightWattage = lightWattage;
    }

    if (darknessThreshold !== undefined) {
      settings.darknessThreshold = darknessThreshold;
    }

    if (autoOffDelaySeconds !== undefined) {
      settings.autoOffDelaySeconds = autoOffDelaySeconds;
    }

    if (mode !== undefined) {
      settings.mode = mode;
    }

    if (manualLightStatus !== undefined) {
      settings.manualLightStatus = manualLightStatus;
    }
    if (electricityRate !== undefined) {
  settings.electricityRate = electricityRate;
}
    await settings.save();

    res.status(200).json({
      message: "Settings updated successfully",
      data: settings,
    });
  } catch (error) {
    res.status(400).json({
      message: "Failed to update settings",
      error: error.message,
    });
  }
};

module.exports = {
  getSettings,
  updateSettings,
};
