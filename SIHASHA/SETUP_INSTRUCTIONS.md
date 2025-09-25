# SIHASHA Healthcare - Offline-to-Online Sync Setup

## 🚀 Complete Setup Guide

### 1. Supabase Database Setup

#### Step 1: Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Create a new project
3. Note down your project URL and anon key

#### Step 2: Run Database Schema
1. Go to your Supabase dashboard
2. Navigate to SQL Editor
3. Copy and paste the contents of `database/supabase_schema.sql`
4. Execute the SQL to create tables, indexes, and policies

#### Step 3: Update Configuration
1. Open `lib/core/config/supabase_config.dart`
2. Replace the URL and anon key with your actual values:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://YOUR-PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR-ACTUAL-ANON-KEY';
  // ... rest of the config
}
```

### 2. Flutter App Setup

#### Step 1: Install Dependencies
```bash
flutter pub get
```

#### Step 2: Run the App
```bash
flutter run -d chrome
```

### 3. Testing the Sync System

#### Step 1: Add Patients Offline
1. Open the app
2. Go to "Add Patient"
3. Fill in patient details
4. Submit the form
5. Patient is stored locally in SQLite

#### Step 2: Test Online Sync
1. Ensure internet connection
2. The app will automatically sync when online
3. Check Supabase dashboard to see synced patients

#### Step 3: Test Conflict Resolution
1. Add a patient offline
2. Modify the same patient in Supabase dashboard
3. Sync again - the system will resolve conflicts based on timestamps

## 📱 Features Implemented

### ✅ Offline Storage
- **SQLite Database**: Local storage with sync status tracking
- **Comprehensive Patient Data**: All 37 fields as requested
- **Sync Queue**: Manages pending sync operations
- **Error Handling**: Tracks sync errors and retries

### ✅ Online Sync
- **Supabase Integration**: Real-time PostgreSQL database
- **Automatic Sync**: Syncs when internet is available
- **Conflict Resolution**: Timestamp-based conflict handling
- **Batch Operations**: Efficient bulk data transfer

### ✅ Authentication & Authorization
- **Role-based Access**: ASHA Worker, PHC Staff, Admin roles
- **Row Level Security**: Users can only access their data
- **Secure Authentication**: Supabase Auth integration

### ✅ REST APIs
- **CRUD Operations**: Create, Read, Update, Delete patients
- **Filtering**: Age, gender, diseases, pregnancy status
- **Pagination**: Handle large datasets efficiently
- **Real-time**: Live updates via WebSocket subscriptions

### ✅ Dashboard Statistics
- **Real-time Counts**: Total patients, pregnant women, children
- **Disease Analytics**: Count by disease type
- **PHC-wise Data**: Filter by Primary Health Center

## 🔧 Technical Architecture

### Database Schema
```
Supabase (PostgreSQL):
├── users (authentication & roles)
├── patients (comprehensive health data)
└── sync_log (sync operation tracking)

SQLite (Offline):
├── patients (local copy with sync_status)
├── sync_queue (pending operations)
└── sync_log (sync history)
```

### Sync Flow
```
1. Patient Added Offline → SQLite (sync_status = 0)
2. Internet Detected → Sync Service Activated
3. Check Conflicts → Resolve by timestamp
4. Push to Supabase → Update sync_status = 1
5. Log Success → Update sync_log
```

### Conflict Resolution
```
Local Updated At > Remote Updated At → Update Supabase
Local Updated At < Remote Updated At → Update Local
Local Updated At = Remote Updated At → Mark as Synced
```

## 🛠️ API Endpoints

### Patient Operations
- `POST /patients` - Create new patient
- `GET /patients` - List patients with filters
- `PATCH /patients` - Update patient
- `DELETE /patients` - Delete patient

### Dashboard APIs
- `GET /patients?select=count(*)` - Total patients
- `GET /patients?maternal_child->is_pregnant=eq.true&select=count(*)` - Pregnant women
- `GET /patients?age=lt.5&select=count(*)` - Children under 5

### Authentication
- `POST /auth/v1/signup` - User registration
- `POST /auth/v1/token` - User login
- `POST /auth/v1/logout` - User logout

## 🔒 Security Features

### Row Level Security (RLS)
- **ASHA Workers**: Can only access their own patients
- **PHC Staff**: Can access all patients in their PHC
- **Admins**: Full access to all data

### Data Encryption
- **In Transit**: HTTPS/TLS encryption
- **At Rest**: Supabase database encryption
- **Local Storage**: SQLite with optional encryption

## 📊 Monitoring & Analytics

### Sync Status Tracking
- Real-time sync status updates
- Error logging and retry mechanisms
- Performance metrics and analytics

### Dashboard Metrics
- Patient registration trends
- Disease prevalence analysis
- Geographic distribution maps
- Immunization coverage reports

## 🚨 Troubleshooting

### Common Issues

#### 1. Sync Not Working
- Check internet connectivity
- Verify Supabase credentials
- Check sync service logs

#### 2. Authentication Errors
- Verify user roles in Supabase
- Check RLS policies
- Ensure proper JWT tokens

#### 3. Data Conflicts
- Check timestamp accuracy
- Verify conflict resolution logic
- Review sync logs

### Debug Commands
```bash
# Check sync status
flutter logs | grep "Sync"

# Test Supabase connection
curl -H "apikey: YOUR_KEY" https://YOUR_PROJECT.supabase.co/rest/v1/patients

# Check SQLite database
sqlite3 sihasha_healthcare.db "SELECT * FROM patients WHERE sync_status = 0;"
```

## 📈 Performance Optimization

### Sync Optimization
- Batch operations for multiple patients
- Incremental sync (only changed data)
- Background sync with retry logic
- Network-aware sync scheduling

### Database Optimization
- Proper indexing on frequently queried fields
- JSON field indexing for complex queries
- Connection pooling for better performance
- Query optimization and caching

## 🔄 Future Enhancements

### Planned Features
- **Offline Maps**: GPS-based patient location tracking
- **Voice Notes**: Audio recording for patient consultations
- **Photo Capture**: Patient photos and document scanning
- **Push Notifications**: Real-time alerts and reminders
- **Analytics Dashboard**: Advanced reporting and insights
- **Multi-language Support**: Regional language interfaces

### Scalability Considerations
- **Microservices**: Break down into smaller services
- **CDN Integration**: Faster content delivery
- **Load Balancing**: Handle increased user load
- **Caching Layer**: Redis for improved performance

## 📞 Support

For technical support or questions:
- Check the troubleshooting section above
- Review the API documentation in `api_examples/rest_api_examples.md`
- Examine the database schemas in `database/` folder
- Test the sync functionality step by step

## 🎯 Success Metrics

### Key Performance Indicators
- **Sync Success Rate**: >99% successful syncs
- **Data Accuracy**: 100% conflict-free data
- **Response Time**: <2 seconds for API calls
- **Offline Capability**: 100% functionality without internet
- **User Satisfaction**: Positive feedback from ASHA workers

---

**🎉 Congratulations!** Your SIHASHA Healthcare app now has a complete offline-to-online sync system with Supabase integration!



