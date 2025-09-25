function validatePayload(body) {
  const required = ["years","classesPerYear","workingDays","maxClassesPerDay","batches","subjects","faculties","classrooms"];
  required.forEach(k => { if (!(k in body)) throw new Error(`Missing field: ${k}`); });
  if (body.subjects.some(s => s.isLab && ![2,3].includes(Number(s.blockSize)))) {
    throw new Error("Lab subjects must have blockSize 2 or 3");
  }
  body.subjects.forEach(s => { if (!s.teacherId) throw new Error(`Subject ${s.name} missing teacherId`); });
  return true;
}

module.exports = { validatePayload };