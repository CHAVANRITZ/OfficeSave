
const LightLog = require("../models/LightLog");
const Settings = require("../models/Settings");

// Get energy consumption and estimated cost
const getEnergyConsumption = async (req, res) => {
  try {
    // Get project settings
    let settings = await Settings.findOne();

    if (!settings) {
      settings = await Settings.create({});
    }

    // Get all light usage sessions
    const lightLogs = await LightLog.find();

    const currentTime = new Date();

    // Start of today
    const startOfToday = new Date();
    startOfToday.setHours(0, 0, 0, 0);

    let totalDurationSeconds = 0;
    let todayDurationSeconds = 0;

    lightLogs.forEach((log) => {
      const sessionEnd = log.turnedOffAt || currentTime;

      // Calculate full session duration
      const durationSeconds = log.turnedOffAt
        ? log.durationSeconds || 0
        : Math.max(
            0,
            Math.floor(
              (currentTime - log.turnedOnAt) / 1000
            )
          );

      totalDurationSeconds += durationSeconds;

      // Calculate today's session overlap
      const overlapStart =
        log.turnedOnAt > startOfToday
          ? log.turnedOnAt
          : startOfToday;

      const overlapEnd =
        sessionEnd < currentTime
          ? sessionEnd
          : currentTime;

      if (overlapEnd > overlapStart) {
        todayDurationSeconds += Math.floor(
          (overlapEnd - overlapStart) / 1000
        );
      }
    });

    // Convert seconds into hours
    const totalHours = totalDurationSeconds / 3600;
    const todayHours = todayDurationSeconds / 3600;

    // Calculate energy in kWh
    const totalEnergy =
      (settings.lightWattage * totalHours) / 1000;

    const todayEnergy =
      (settings.lightWattage * todayHours) / 1000;

    // Calculate estimated electricity cost
    const totalCost =
      totalEnergy * settings.electricityRate;

    const todayCost =
      todayEnergy * settings.electricityRate;

    res.status(200).json({
      data: {
        lightWattage: settings.lightWattage,
        electricityRate: settings.electricityRate,

        totalDurationSeconds,
        todayDurationSeconds,

        totalEnergyConsumedKWh: Number(
          totalEnergy.toFixed(6)
        ),

        todayEnergyConsumedKWh: Number(
          todayEnergy.toFixed(6)
        ),

        totalEstimatedCost: Number(
          totalCost.toFixed(2)
        ),

        todayEstimatedCost: Number(
          todayCost.toFixed(2)
        ),
      },
    });
  } catch (error) {
    res.status(500).json({
      message: "Failed to calculate energy consumption",
      error: error.message,
    });
  }
};

module.exports = {
  getEnergyConsumption,
};
