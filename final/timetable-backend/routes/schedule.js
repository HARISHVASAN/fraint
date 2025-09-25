const express = require("express");
const router = express.Router();
const { validatePayload } = require("../utils/validators");
const { schedule } = require("../utils/scheduler");
const { periodsDef, toFrontend } = require("../utils/formatters");

router.post("/generate", (req, res) => {
  try {
    validatePayload(req.body);

    const {
      years,
      classesPerYear,
      workingDays,
      maxClassesPerDay,
      classrooms,
      faculties,
      subjects,
      batches,
    } = req.body;

    const { timetable, remaining } = schedule({
      years,
      classesPerYear,
      workingDays,
      maxClassesPerDay,
      classrooms,
      faculties,
      subjects,
      batches,
    });

    const periods = periodsDef(maxClassesPerDay);
    const formattedTimetable = toFrontend(timetable, periods);

    res.json({ timetable: formattedTimetable, remaining });
  } catch (e) {
    console.error("Schedule generation error:", e.message || e);
    res.status(400).json({ message: e.message || "Bad Request" });
  }
});

module.exports = router;