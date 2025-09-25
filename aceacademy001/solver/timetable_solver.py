#!/usr/bin/env python3
"""
ACE Academy Timetable Solver using Google OR-Tools CP-SAT
"""

import json
import sys
from ortools.sat.python import cp_model
from typing import Dict, List, Any, Tuple
import random

class TimetableSolver:
    def __init__(self, data: Dict[str, Any]):
        self.data = data
        self.model = cp_model.CpModel()
        self.solver = cp_model.CpSolver()
        
        # Set solver parameters
        self.solver.parameters.max_time_in_seconds = 15.0  # 15 second timeout
        self.solver.parameters.random_seed = 42  # Deterministic results
        
        # Extract data
        self.classes = data['classes']
        self.subjects = data['subjects']
        self.teachers = data['teachers']
        self.rooms = data['rooms']
        self.time_slots = data['timeSlots']
        self.academic_year = data['academicYear']
        self.semester = data['semester']
        
        # Days of the week
        self.days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday']
        
        # Variables
        self.assignments = {}  # (class_id, subject_id, teacher_id, day, slot) -> BoolVar
        self.room_assignments = {}  # (class_id, day, slot) -> IntVar (room_id)
        
        # Constraints tracking
        self.constraints_added = 0
        self.warnings = []
        
    def create_variables(self):
        """Create CP-SAT variables for the timetable problem"""
        
        # Create assignment variables
        for class_info in self.classes:
            class_id = class_info['id']
            
            # Get subjects for this class
            class_subjects = [s for s in self.subjects if s['classId'] == class_id]
            
            for subject in class_subjects:
                subject_id = subject['id']
                weekly_periods = subject['weeklyPeriods']
                
                # Get teachers who can teach this subject
                available_teachers = [t for t in self.teachers if subject_id in t['subjects']]
                
                if not available_teachers:
                    self.warnings.append(f"No teacher available for subject {subject['name']} in class {class_info['name']}")
                    continue
                
                # Create variables for each possible assignment
                for teacher in available_teachers:
                    teacher_id = teacher['id']
                    
                    for day in self.days:
                        for slot in range(1, len(self.time_slots) + 1):
                            var_name = f"assign_{class_id}_{subject_id}_{teacher_id}_{day}_{slot}"
                            self.assignments[(class_id, subject_id, teacher_id, day, slot)] = \
                                self.model.NewBoolVar(var_name)
        
        # Create room assignment variables
        for class_info in self.classes:
            class_id = class_info['id']
            for day in self.days:
                for slot in range(1, len(self.time_slots) + 1):
                    var_name = f"room_{class_id}_{day}_{slot}"
                    self.room_assignments[(class_id, day, slot)] = \
                        self.model.NewIntVar(0, len(self.rooms) - 1, var_name)
    
    def add_constraints(self):
        """Add constraints to the CP-SAT model"""
        
        # Constraint 1: Each class must have exactly the required number of periods per subject per week
        for class_info in self.classes:
            class_id = class_info['id']
            class_subjects = [s for s in self.subjects if s['classId'] == class_id]
            
            for subject in class_subjects:
                subject_id = subject['id']
                required_periods = subject['weeklyPeriods']
                
                # Sum of all possible assignments for this subject
                subject_assignments = []
                for (c_id, s_id, t_id, day, slot), var in self.assignments.items():
                    if c_id == class_id and s_id == subject_id:
                        subject_assignments.append(var)
                
                if subject_assignments:
                    self.model.Add(sum(subject_assignments) == required_periods)
                    self.constraints_added += 1
        
        # Constraint 2: No teacher can teach two classes at the same time
        for teacher in self.teachers:
            teacher_id = teacher['id']
            
            for day in self.days:
                for slot in range(1, len(self.time_slots) + 1):
                    teacher_assignments = []
                    for (c_id, s_id, t_id, day_slot, slot_num), var in self.assignments.items():
                        if t_id == teacher_id and day_slot == day and slot_num == slot:
                            teacher_assignments.append(var)
                    
                    if len(teacher_assignments) > 1:
                        self.model.Add(sum(teacher_assignments) <= 1)
                        self.constraints_added += 1
        
        # Constraint 3: No class can have two subjects at the same time
        for class_info in self.classes:
            class_id = class_info['id']
            
            for day in self.days:
                for slot in range(1, len(self.time_slots) + 1):
                    class_assignments = []
                    for (c_id, s_id, t_id, day_slot, slot_num), var in self.assignments.items():
                        if c_id == class_id and day_slot == day and slot_num == slot:
                            class_assignments.append(var)
                    
                    if len(class_assignments) > 1:
                        self.model.Add(sum(class_assignments) <= 1)
                        self.constraints_added += 1
        
        # Constraint 4: Teacher availability
        for teacher in self.teachers:
            teacher_id = teacher['id']
            availability = teacher.get('availability', [])
            
            for day_info in availability:
                day = day_info['day']
                available_slots = day_info['slots']
                
                # If teacher is not available on certain slots, set those assignments to 0
                for slot in range(1, len(self.time_slots) + 1):
                    if slot not in available_slots:
                        for (c_id, s_id, t_id, day_slot, slot_num), var in self.assignments.items():
                            if t_id == teacher_id and day_slot == day and slot_num == slot:
                                self.model.Add(var == 0)
                                self.constraints_added += 1
        
        # Constraint 5: Room capacity constraints
        for room in self.rooms:
            room_id = room['id']
            room_capacity = room['capacity']
            
            for day in self.days:
                for slot in range(1, len(self.time_slots) + 1):
                    # Find all classes that could use this room
                    classes_using_room = []
                    for class_info in self.classes:
                        class_id = class_info['id']
                        class_capacity = class_info['capacity']
                        
                        if class_capacity <= room_capacity:
                            classes_using_room.append(class_id)
                    
                    # Constraint: only one class can use a room at a time
                    if len(classes_using_room) > 1:
                        room_assignments = []
                        for class_id in classes_using_room:
                            room_var = self.room_assignments.get((class_id, day, slot))
                            if room_var is not None:
                                room_assignments.append(room_var)
                        
                        if room_assignments:
                            # This is a simplified constraint - in practice, you'd need more complex room assignment logic
                            pass
    
    def add_objective(self):
        """Add objective function to minimize gaps and balance load"""
        
        # Minimize gaps for teachers (soft constraint)
        teacher_gaps = []
        for teacher in self.teachers:
            teacher_id = teacher['id']
            
            for day in self.days:
                day_assignments = []
                for (c_id, s_id, t_id, day_slot, slot_num), var in self.assignments.items():
                    if t_id == teacher_id and day_slot == day:
                        day_assignments.append((slot_num, var))
                
                # Sort by slot number
                day_assignments.sort(key=lambda x: x[0])
                
                # Add gap penalties
                for i in range(len(day_assignments) - 1):
                    current_slot = day_assignments[i][0]
                    next_slot = day_assignments[i + 1][0]
                    gap = next_slot - current_slot - 1
                    
                    if gap > 0:
                        gap_var = self.model.NewIntVar(0, gap, f"gap_{teacher_id}_{day}_{current_slot}")
                        self.model.Add(gap_var == gap)
                        teacher_gaps.append(gap_var)
        
        # Minimize total gaps
        if teacher_gaps:
            self.model.Minimize(sum(teacher_gaps))
    
    def solve(self) -> Tuple[bool, List[Dict], float, List[str]]:
        """Solve the timetable problem"""
        
        try:
            # Create variables and constraints
            self.create_variables()
            self.add_constraints()
            self.add_objective()
            
            # Solve the problem
            status = self.solver.Solve(self.model)
            
            if status == cp_model.OPTIMAL or status == cp_model.FEASIBLE:
                # Extract solution
                solution = self.extract_solution()
                score = self.solver.ObjectiveValue() if hasattr(self.solver, 'ObjectiveValue') else 0
                
                return True, solution, score, self.warnings
            else:
                error_msg = f"Solver status: {self.solver.StatusName(status)}"
                if status == cp_model.INFEASIBLE:
                    error_msg = "No feasible solution found. Try relaxing constraints."
                elif status == cp_model.UNKNOWN:
                    error_msg = "Solver timeout or unknown error."
                
                return False, [], 0, [error_msg]
                
        except Exception as e:
            return False, [], 0, [f"Solver error: {str(e)}"]
    
    def extract_solution(self) -> List[Dict]:
        """Extract the solution from the solver"""
        
        solution = []
        
        for (class_id, subject_id, teacher_id, day, slot), var in self.assignments.items():
            if self.solver.Value(var) == 1:
                # Find the corresponding time slot
                time_slot = self.time_slots[slot - 1]
                
                # Find room (simplified - assign first available room)
                room_id = self.rooms[0]['id'] if self.rooms else None
                
                solution.append({
                    'classId': class_id,
                    'subjectId': subject_id,
                    'teacherId': teacher_id,
                    'roomId': room_id,
                    'day': day,
                    'slot': slot,
                    'startTime': time_slot['startTime'],
                    'endTime': time_slot['endTime'],
                })
        
        return solution

def main():
    """Main function to solve timetable problem"""
    try:
        # Read input from stdin
        input_data = json.loads(sys.stdin.read())
        
        # Create solver
        solver = TimetableSolver(input_data)
        
        # Solve the problem
        success, solution, score, warnings = solver.solve()
        
        # Prepare output
        output = {
            'success': success,
            'data': solution,
            'score': score,
            'warnings': warnings,
            'constraints_added': solver.constraints_added,
        }
        
        if not success:
            output['error'] = warnings[0] if warnings else 'Unknown error'
        
        # Output result
        print(json.dumps(output))
        
    except Exception as e:
        error_output = {
            'success': False,
            'error': f'Failed to process input: {str(e)}',
            'data': [],
            'score': 0,
            'warnings': [],
        }
        print(json.dumps(error_output))

if __name__ == '__main__':
    main()


