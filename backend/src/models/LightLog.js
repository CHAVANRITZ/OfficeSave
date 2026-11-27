
const mongoose = require("mongoose");

const lightLogSchema = new mongoose.Schema(
  {
    turnedOnAt: {
      type: Date,
      required: true,
    },

    turnedOffAt: {
      type: Date,
      default: null,
    },

    durationSeconds: {
      type: Number,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("LightLog", lightLogSchema);
