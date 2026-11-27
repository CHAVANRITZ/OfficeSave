
const mongoose = require("mongoose");

const settingsSchema = new mongoose.Schema(
  {
    lightWattage: {
      type: Number,
      default: 20,
      min: 1,
    },


electricityRate: {
  type: Number,
  default: 8,
  min: 0,
},


    darknessThreshold: {
      type: Number,
      default: 2000,
      min: 0,
    },

    autoOffDelaySeconds: {
      type: Number,
      default: 60,
      min: 1,
    },

    // Operating mode selected by the user
    mode: {
      type: String,
      enum: ["AUTO", "MANUAL"],
      default: "AUTO",
    },

    // User's manual light command
    manualLightStatus: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("Settings", settingsSchema);
