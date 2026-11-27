
const mongoose = require("mongoose");

const sensorDataSchema = new mongoose.Schema(
  {
    motionDetected: {
      type: Boolean,
      default: false,
    },

    lightIntensity: {
      type: Number,
      required: true,
      min: 0,
    },

    lightStatus: {
      type: Boolean,
      default: false,
    },

    mode: {
      type: String,
      enum: ["AUTO", "MANUAL"],
      default: "AUTO",
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("SensorData", sensorDataSchema);
