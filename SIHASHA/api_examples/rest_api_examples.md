# SIHASHA Healthcare REST API Examples

## Base URL
```
https://kelaodjuqloacgrrbdea.supabase.co/rest/v1/
```

## Authentication
All requests require the `apikey` header:
```
apikey: YOUR_SUPABASE_ANON_KEY
Authorization: Bearer YOUR_JWT_TOKEN
```

## 1. Patient Operations

### Create Patient
```bash
POST /patients
Content-Type: application/json

{
  "local_id": "local-uuid-123",
  "name": "Priya Sharma",
  "age": 28,
  "gender": "female",
  "mobile": "9876543210",
  "address": {
    "village": "Village Name",
    "district": "District Name",
    "state": "State Name",
    "pincode": "123456"
  },
  "family_details": {
    "father_name": "Ram Sharma",
    "mother_name": "Sita Sharma",
    "spouse_name": "Raj Kumar",
    "number_of_family_members": 4
  },
  "occupation": "Housewife",
  "income_level": "Below Poverty Line",
  "education_level": "Primary",
  "health_details": {
    "height": 155.5,
    "weight": 55.0,
    "blood_group": "B+",
    "existing_diseases": ["Diabetes", "Hypertension"],
    "has_disability": false,
    "current_medications": "Metformin 500mg"
  },
  "maternal_child": {
    "is_pregnant": true,
    "has_children": true,
    "children_immunized": true,
    "immunization_status": "Complete"
  },
  "emergency_contact": {
    "name": "Raj Kumar",
    "phone": "9876543211",
    "relation": "Husband"
  },
  "created_by": "user-uuid",
  "phc_id": "PHC001",
  "sync_status": "synced"
}
```

### Get All Patients
```bash
GET /patients?select=*
```

### Get Patients with Filters
```bash
# Filter by age range
GET /patients?age=gte.18&age=lte.65

# Filter by gender
GET /patients?gender=eq.female

# Filter by pregnancy status
GET /patients?maternal_child->is_pregnant=eq.true

# Filter by diseases
GET /patients?health_details->existing_diseases=cs.["Diabetes"]

# Filter by PHC
GET /patients?phc_id=eq.PHC001

# Combined filters
GET /patients?age=gte.18&gender=eq.female&maternal_child->is_pregnant=eq.true
```

### Update Patient
```bash
PATCH /patients?id=eq.patient-uuid
Content-Type: application/json

{
  "name": "Priya Sharma Updated",
  "age": 29,
  "updated_at": "2024-01-15T10:30:00Z"
}
```

### Delete Patient
```bash
DELETE /patients?id=eq.patient-uuid
```

## 2. Dashboard Statistics

### Get Dashboard Stats
```bash
GET /patients?select=count(*)
```

### Get Pregnant Women Count
```bash
GET /patients?maternal_child->is_pregnant=eq.true&select=count(*)
```

### Get Children Under 5 Count
```bash
GET /patients?age=lt.5&select=count(*)
```

### Get Disease-wise Count
```bash
# Get all patients with diseases
GET /patients?health_details->existing_diseases=not.is.null

# Count by specific disease
GET /patients?health_details->existing_diseases=cs.["Diabetes"]&select=count(*)
```

## 3. Authentication

### Sign Up ASHA Worker
```bash
POST /auth/v1/signup
Content-Type: application/json

{
  "email": "asha1@example.com",
  "password": "securepassword123",
  "data": {
    "full_name": "Priya Sharma",
    "role": "asha_worker",
    "asha_worker_id": "ASHA001"
  }
}
```

### Sign Up PHC Staff
```bash
POST /auth/v1/signup
Content-Type: application/json

{
  "email": "phc1@example.com",
  "password": "securepassword123",
  "data": {
    "full_name": "Dr. Rajesh Kumar",
    "role": "phc_staff",
    "phc_id": "PHC001"
  }
}
```

### Sign In
```bash
POST /auth/v1/token?grant_type=password
Content-Type: application/json

{
  "email": "asha1@example.com",
  "password": "securepassword123"
}
```

## 4. Sync Operations

### Get Pending Sync Patients
```bash
GET /patients?sync_status=eq.pending
```

### Mark Patient as Synced
```bash
PATCH /patients?id=eq.patient-uuid
Content-Type: application/json

{
  "sync_status": "synced",
  "last_sync_at": "2024-01-15T10:30:00Z"
}
```

### Log Sync Operation
```bash
POST /sync_log
Content-Type: application/json

{
  "user_id": "user-uuid",
  "patient_id": "patient-uuid",
  "action": "create",
  "sync_status": "success",
  "error_message": null
}
```

## 5. Real-time Subscriptions

### Subscribe to Patient Changes
```javascript
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Listen to new patients
supabase
  .channel('patients_channel')
  .on('postgres_changes', {
    event: 'INSERT',
    schema: 'public',
    table: 'patients'
  }, (payload) => {
    console.log('New patient:', payload.new);
  })
  .subscribe();

// Listen to patient updates
supabase
  .channel('patients_channel')
  .on('postgres_changes', {
    event: 'UPDATE',
    schema: 'public',
    table: 'patients'
  }, (payload) => {
    console.log('Updated patient:', payload.new);
  })
  .subscribe();
```

## 6. Error Handling

### Common Error Responses
```json
{
  "code": "23505",
  "details": "Key (email)=(user@example.com) already exists.",
  "hint": null,
  "message": "duplicate key value violates unique constraint \"users_email_key\""
}
```

### Rate Limiting
```json
{
  "message": "Too many requests",
  "code": "429"
}
```

## 7. Batch Operations

### Batch Create Patients
```bash
POST /patients
Content-Type: application/json

[
  {
    "local_id": "local-uuid-1",
    "name": "Patient 1",
    "age": 25,
    "gender": "female",
    // ... other fields
  },
  {
    "local_id": "local-uuid-2", 
    "name": "Patient 2",
    "age": 30,
    "gender": "male",
    // ... other fields
  }
]
```

## 8. Pagination

### Get Patients with Pagination
```bash
# Get first 10 patients
GET /patients?select=*&limit=10&offset=0

# Get next 10 patients
GET /patients?select=*&limit=10&offset=10
```

## 9. Sorting

### Sort Patients
```bash
# Sort by name ascending
GET /patients?select=*&order=name.asc

# Sort by created_at descending
GET /patients?select=*&order=created_at.desc

# Sort by multiple fields
GET /patients?select=*&order=age.asc,name.asc
```

## 10. Search

### Search Patients by Name
```bash
GET /patients?name=ilike.*priya*
```

### Search by Village
```bash
GET /patients?address->village=ilike.*village*
```



