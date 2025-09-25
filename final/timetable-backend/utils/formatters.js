function periodsDef(maxClassesPerDay) {
  const base = [
    { code: "P1", time: "09:00-09:50" },
    { code: "P2", time: "09:50-10:40" },
    { code: "P3", time: "10:40-11:30" },
    { code: "P4", time: "11:30-12:20" },
    { code: "LUNCH", time: "12:20-13:25" },
    { code: "P5", time: "13:25-14:15" },
    { code: "P6", time: "14:15-15:05" },
    { code: "P7", time: "15:05-15:55" }
  ];
  return base.slice(0, maxClassesPerDay + 1);
}

function colorForSubject(s) {
  const colors = ["#4fc3f7","#f06292","#81c784","#ba68c8","#4db6ac","#ffb74d","#aed581","#7986cb","#e57373","#64b5f6"];
  if (!s) return "#f0f0f0";
  let hash = 0;
  for (let i = 0; i < s.length; i++) hash = s.charCodeAt(i) + ((hash << 5) - hash);
  return colors[Math.abs(hash % colors.length)];
}

function toFrontend(timetableRaw, periods) {
  const out = [];
  for (const [batch, days] of Object.entries(timetableRaw)) {
    for (const [day, slots] of Object.entries(days)) {
      const dayData = { batch, day, periods: [] };
      slots.forEach((cls, idx) => {
        const period = periods[idx] || { code: `P${idx + 1}`, time: "TBD" };
        if (cls && cls.subject === "Lunch Break") {
          dayData.periods.push({ period: period.code, time: period.time, subject: "Lunch Break", faculty: "", classroom: "", color: "#7986cb" });
          return;
        }
        if (cls) {
          dayData.periods.push({
            period: period.code,
            time: period.time,
            subject: cls.subject || "",
            faculty: cls.faculty || "",
            classroom: cls.classroom || "",
            color: colorForSubject(cls.subject || "")
          });
        } else {
          dayData.periods.push({ period: period.code, time: period.time, subject: "", faculty: "", classroom: "", color: "#f0f0f0" });
        }
      });
      out.push(dayData);
    }
  }
  return out;
}

module.exports = { periodsDef, toFrontend, colorForSubject };