import React, { useState } from 'react';
import './App.css';

function App() {
  const [timetable, setTimetable] = useState([]);
  const [remaining, setRemaining] = useState({});
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const samplePayload = {
    years: 1,
    classesPerYear: 1,
    workingDays: 5,
    maxClassesPerDay: 7,
    classrooms: [
      { name: "Room101", capacity: 70, type: "lecture" },
      { name: "Lab1", capacity: 35, type: "lab" }
    ],
    faculties: [
      { id: "T1", name: "Prof A", subjects: ["Math", "Physics"], avgLeavesPerMonth: 2 },
      { id: "T2", name: "Prof B", subjects: ["Chemistry Lab"], avgLeavesPerMonth: 0 }
    ],
    subjects: [
      { name: "Math", code: "M101", classesPerWeek: 4, classesPerDayMax: 2, isLab: false, teacherId: "T1" },
      { name: "Physics", code: "P101", classesPerWeek: 3, classesPerDayMax: 2, isLab: false, teacherId: "T1" },
      { name: "Chemistry Lab", code: "L201", classesPerWeek: 3, classesPerDayMax: 3, isLab: true, blockSize: 2, teacherId: "T2" }
    ],
    batches: [
      { name: "1A", year: 1, department: "CSE", studentsCount: 60 }
    ]
  };

  const generateTimetable = async () => {
    setLoading(true);
    setError('');
    try {
      const response = await fetch(`${process.env.REACT_APP_BACKEND_BASE_URL}/api/schedule/generate`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(samplePayload),
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }

      const data = await response.json();
      setTimetable(data.timetable || []);
      setRemaining(data.remaining || {});
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const exportJSON = (batch) => {
    const batchData = timetable.filter(t => t.batch === batch);
    const dataStr = JSON.stringify(batchData, null, 2);
    const dataUri = 'data:application/json;charset=utf-8,'+ encodeURIComponent(dataStr);
    
    const exportFileDefaultName = `${batch}_timetable.json`;
    
    const linkElement = document.createElement('a');
    linkElement.setAttribute('href', dataUri);
    linkElement.setAttribute('download', exportFileDefaultName);
    linkElement.click();
  };

  const printTimetable = () => {
    window.print();
  };

  const batches = [...new Set(timetable.map(t => t.batch))];
  const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

  return (
    <div className="App">
      <header className="App-header">
        <h1>AI-Powered Timetable Generator</h1>
        <button onClick={generateTimetable} disabled={loading} className="generate-btn">
          {loading ? 'Generating...' : 'Generate Timetable'}
        </button>
        {error && <div className="error">Error: {error}</div>}
      </header>

      {timetable.length > 0 && (
        <div className="timetable-container">
          {batches.map(batch => (
            <div key={batch} className="batch-section">
              <div className="batch-header">
                <h2>Batch {batch}</h2>
                <div className="action-buttons">
                  <button onClick={() => exportJSON(batch)} className="export-btn">
                    📄 Export JSON
                  </button>
                  <button onClick={printTimetable} className="print-btn">
                    🖨️ Print
                  </button>
                </div>
              </div>
              
              <div className="timetable-grid">
                <table className="timetable-table">
                  <thead>
                    <tr>
                      <th>Time</th>
                      {days.map(day => <th key={day}>{day}</th>)}
                    </tr>
                  </thead>
                  <tbody>
                    {['P1', 'P2', 'P3', 'P4', 'LUNCH', 'P5', 'P6', 'P7'].map(period => {
                      const periodData = {};
                      days.forEach(day => {
                        const dayData = timetable.find(t => t.batch === batch && t.day === day);
                        const periodInfo = dayData?.periods.find(p => p.period === period);
                        periodData[day] = periodInfo;
                      });

                      return (
                        <tr key={period}>
                          <td className="time-slot">
                            <div className="period-code">{period}</div>
                            <div className="time-range">
                              {periodData[days[0]]?.time || 'N/A'}
                            </div>
                          </td>
                          {days.map(day => {
                            const info = periodData[day];
                            return (
                              <td 
                                key={day} 
                                className="period-cell"
                                style={{ backgroundColor: info?.color || '#f0f0f0' }}
                              >
                                {info?.subject && (
                                  <div className="period-content">
                                    <div className="subject-name">{info.subject}</div>
                                    {info.faculty && <div className="faculty-name">{info.faculty}</div>}
                                    {info.classroom && <div className="classroom-name">{info.classroom}</div>}
                                  </div>
                                )}
                              </td>
                            );
                          })}
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>

              {remaining[batch] && (
                <div className="remaining-subjects">
                  <h3>Remaining Unassigned Classes:</h3>
                  {Object.entries(remaining[batch])
                    .filter(([_, count]) => count > 0)
                    .map(([subject, count]) => (
                      <span key={subject} className="remaining-item">
                        {subject}: {count} classes
                      </span>
                    ))}
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

export default App;
