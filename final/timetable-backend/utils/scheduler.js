const LUNCH_BREAK_SLOT = 4;

function canAssignBlock(daySlots, slot, blockSize, subjectName, subjectType) {
  for (let i = slot; i < slot + blockSize; i++) {
    if (i >= daySlots.length || daySlots[i] !== null) return false;
  }
  if (subjectType === "theory") {
    if (slot > 0 && daySlots[slot - 1]?.subjectType === "theory") return false;
    if (slot + blockSize < daySlots.length && daySlots[slot + blockSize]?.subjectType === "theory") return false;
  }
  return true;
}

function isFacultyFree(timetable, facultyName, day, slot, blockSize) {
  for (const batch in timetable) {
    for (let i = slot; i < slot + blockSize; i++) {
      if (timetable[batch][day][i]?.faculty === facultyName) return false;
    }
  }
  return true;
}

function isClassroomFree(timetable, classroomName, day, slot, blockSize) {
  for (const batch in timetable) {
    for (let i = slot; i < slot + blockSize; i++) {
      if (timetable[batch][day][i]?.classroom === classroomName) return false;
    }
  }
  return true;
}

function countConsecutiveTheoryForFaculty(daySlots, facultyName, slot) {
  let count = 0;
  for (let i = slot - 1; i >= 0; i--) {
    if (daySlots[i]?.faculty === facultyName && daySlots[i]?.subjectType === "theory") count++;
    else break;
  }
  for (let i = slot + 1; i < daySlots.length; i++) {
    if (daySlots[i]?.faculty === facultyName && daySlots[i]?.subjectType === "theory") count++;
    else break;
  }
  return count;
}

function buildFacultyCapacityMap(faculties, maxWeeklyClasses = 30) {
  const out = {};
  faculties.forEach(f => {
    const effectiveDays = Math.max(0, 20 - (f.avgLeavesPerMonth || 0));
    const capacity = Math.floor((effectiveDays / 20) * maxWeeklyClasses);
    out[f.id] = capacity;
  });
  return out;
}

function schedule(inputs) {
  const { batches, subjects, faculties, classrooms, workingDays, maxClassesPerDay } = inputs;
  const days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"].slice(0, workingDays);

  const timetable = {};
  batches.forEach(b => {
    timetable[b.name] = {};
    days.forEach(d => {
      const slots = Array(maxClassesPerDay + 1).fill(null);
      slots[LUNCH_BREAK_SLOT] = { subject: "Lunch Break" };
      timetable[b.name][d] = slots;
    });
  });

  const remaining = {};
  batches.forEach(b => {
    remaining[b.name] = {};
    subjects.forEach(s => { remaining[b.name][s.name] = s.classesPerWeek; });
  });

  const facultyAssignedCount = {};
  faculties.forEach(f => { facultyAssignedCount[f.id] = 0; });
  const facultyCapacity = buildFacultyCapacityMap(faculties, workingDays * (maxClassesPerDay - 1));

  for (const batch of batches) {
    const daySlotPairs = [];
    for (const day of days) {
      for (let slot = 0; slot < maxClassesPerDay + 1; slot++) {
        if (slot === LUNCH_BREAK_SLOT) continue;
        daySlotPairs.push({ day, slot });
      }
    }

    for (let i = daySlotPairs.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [daySlotPairs[i], daySlotPairs[j]] = [daySlotPairs[j], daySlotPairs[i]];
    }

    for (const { day, slot } of daySlotPairs) {
      if (timetable[batch.name][day][slot] !== null) continue;

      const labSubs = subjects.filter(s => remaining[batch.name][s.name] > 0 && s.isLab);
      const theorySubs = subjects.filter(s => remaining[batch.name][s.name] > 0 && !s.isLab);

      labSubs.sort((a, b) => (Number(b.blockSize || 2) - Number(a.blockSize || 2)) || (remaining[batch.name][b.name] - remaining[batch.name][a.name]));
      theorySubs.sort((a, b) => remaining[batch.name][b.name] - remaining[batch.name][a.name]);

      let assigned = false;
      for (const subject of [...labSubs, ...theorySubs]) {
        const blockSize = subject.isLab ? (Number(subject.blockSize) || 2) : 1;
        const subjectType = subject.isLab ? "lab" : "theory";

        if (!canAssignBlock(timetable[batch.name][day], slot, blockSize, subject.name, subjectType)) continue;

        const teacher = faculties.find(f => f.id === subject.teacherId && (f.subjects || []).includes(subject.name));
        if (!teacher) continue;

        if (facultyAssignedCount[teacher.id] >= facultyCapacity[teacher.id]) continue;
        if (!isFacultyFree(timetable, teacher.name, day, slot, blockSize)) continue;

        if (subjectType === "theory") {
          const consec = countConsecutiveTheoryForFaculty(timetable[batch.name][day], teacher.name, slot);
          if (consec >= 2) continue;
        }

        const room = classrooms.find(c => {
          if (subject.isLab && c.type !== "lab") return false;
          if (!subject.isLab && c.type !== "lecture") return false;
          if (c.capacity < batch.studentsCount) return false;
          return isClassroomFree(timetable, c.name, day, slot, blockSize);
        });
        if (!room) continue;

        for (let b = 0; b < blockSize; b++) {
          timetable[batch.name][day][slot + b] = {
            subject: subject.name,
            subjectType,
            faculty: teacher.name,
            classroom: room.name
          };
        }
        remaining[batch.name][subject.name] -= blockSize;
        facultyAssignedCount[teacher.id] += blockSize;

        assigned = true;
        break;
      }

      if (!assigned) continue;
    }
  }

  return { timetable, remaining };
}

module.exports = { schedule, LUNCH_BREAK_SLOT };
