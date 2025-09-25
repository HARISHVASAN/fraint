# EHR Companion - ASHA & PHC Healthcare Management

A complete offline-first community EHR companion for ASHA and PHC workers using Flutter + Firebase with a modern dark UI featuring purple accents and glowing buttons.

## Features

### Core Functionality
- **Offline-First Architecture**: Works completely offline with automatic sync when online
- **FHIR R4 Compliant**: All data models follow FHIR R4 standards for interoperability
- **Role-Based Access**: Separate dashboards for ASHA, PHC, and Admin users
- **Encrypted Storage**: AES-256 encrypted local storage with secure key management
- **Real-time Sync**: Outbox pattern with conflict resolution and sync status indicators

### Healthcare Workflows
- **Patient Registration**: FHIR-compliant patient data with photo capture and voice input
- **ANC Management**: 4-visit ANC schedule with PMSMA reminders
- **Immunization Tracking**: National Immunization Schedule (NIS) compliance
- **Reminder System**: Local notifications for due/overdue visits and vaccinations
- **Care Plans**: Comprehensive care planning and tracking

### Technical Features
- **Multilingual Support**: English, Hindi, Tamil with offline speech-to-text
- **Voice Input**: Offline speech recognition for Indian languages
- **Data Export**: FHIR Bundle export for ABDM compliance
- **Consent Management**: Built-in consent tracking for data sharing
- **Analytics**: Coverage reports and health indicators

## Architecture

### Tech Stack
- **Frontend**: Flutter with Material 3 design
- **Backend**: Firebase (Auth, Firestore, Storage, Messaging)
- **Local Storage**: Hive with AES-256 encryption
- **State Management**: Riverpod
- **Navigation**: Go Router
- **Animations**: Flutter Animate

### Data Models
- **Patient**: FHIR R4 Patient resource with custom ASHA/PHC fields
- **Encounter**: Visit records for ANC, immunization, and general checkups
- **Immunization**: Vaccination records with NIS compliance
- **Observation**: Clinical observations and vital signs
- **CarePlan**: Care planning and management
- **Bundle**: FHIR Bundle for data export

### Security
- **Encryption**: AES-256 encrypted local storage
- **Authentication**: Firebase Auth with phone OTP
- **Authorization**: Role-based access control
- **Consent**: Built-in consent management for data sharing
- **Audit**: Complete audit trail for all data operations

## Setup Instructions

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Firebase project

### 1. Clone the Repository
```bash
git clone <repository-url>
cd ehr_companion
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Configuration

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication, Firestore, Storage, and Cloud Messaging

#### Configure Authentication
1. Enable Phone Authentication
2. Add your app's SHA-1 fingerprint for Android
3. Configure OTP settings for India

#### Configure Firestore
1. Create Firestore database
2. Enable offline persistence
3. Set up security rules (see `firestore.rules`)

#### Configure Storage
1. Create Cloud Storage bucket
2. Configure security rules for patient photos

#### Add Configuration Files
1. Download `google-services.json` for Android
2. Download `GoogleService-Info.plist` for iOS
3. Place them in the appropriate directories

### 4. Generate Code
```bash
flutter packages pub run build_runner build
```

### 5. Run the App
```bash
flutter run
```

## Project Structure

```
lib/
├── models/                 # FHIR R4 compliant data models
│   ├── fhir_models.dart   # Core FHIR resources
│   ├── patient.dart       # Patient model
│   ├── encounter.dart     # Encounter model
│   ├── immunization.dart  # Immunization model
│   ├── observation.dart   # Observation model
│   ├── care_plan.dart     # CarePlan model
│   ├── bundle.dart        # Bundle model
│   ├── user.dart          # User and authentication
│   ├── reminder.dart      # Reminder system
│   └── outbox.dart        # Offline sync
├── services/              # Core services
│   ├── hive_store.dart    # Encrypted local storage
│   ├── sync_service.dart  # Offline sync
│   ├── auth_service.dart  # Authentication
│   ├── notification_service.dart # Notifications
│   ├── reminder_service.dart # Reminder management
│   ├── speech_service.dart # Speech-to-text
│   └── fhir_service.dart  # FHIR export
├── screens/               # UI screens
│   ├── splash_screen.dart
│   ├── auth/
│   └── dashboard/
├── widgets/               # Reusable widgets
│   ├── glowing_widgets.dart
│   └── common_widgets.dart
├── theme/                 # App theming
│   └── app_theme.dart
└── utils/                 # Utilities
```

## Configuration

### Firebase Security Rules

#### Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // ASHA workers can access patients in their village
    match /patients/{patientId} {
      allow read, write: if request.auth != null && 
        (resource.data.ashaWorkerId == request.auth.uid ||
         request.auth.token.role == 'admin');
    }
    
    // PHC workers can access all patients
    match /patients/{patientId} {
      allow read, write: if request.auth != null && 
        request.auth.token.role in ['phc', 'admin'];
    }
  }
}
```

#### Storage Rules
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /patient-photos/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && 
        request.auth.uid == userId;
    }
  }
}
```

### Environment Configuration

#### Android
1. Add to `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

#### iOS
1. Add to `ios/Runner/Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access for voice input</string>
<key>NSCameraUsageDescription</key>
<string>This app needs camera access for patient photos</string>
```

## Usage

### For ASHA Workers
1. **Login**: Use phone number and OTP
2. **Add Patient**: Register new patients with photo and voice input
3. **Schedule Visits**: Set up ANC and immunization reminders
4. **Track Progress**: Monitor patient care and coverage

### For PHC Workers
1. **Analytics**: View coverage reports and health indicators
2. **Management**: Oversee ASHA workers and patient care
3. **Export Data**: Generate FHIR bundles for reporting

### For Administrators
1. **User Management**: Manage ASHA and PHC workers
2. **System Configuration**: Configure reminders and notifications
3. **Audit Trails**: Monitor system usage and data access

## Data Export

### FHIR Bundle Export
The app can export patient data as FHIR R4 compliant bundles:

```dart
// Export patient data
final bundle = await FhirService().createPatientBundle(
  patientId: 'patient123',
  purpose: 'abdm_exchange',
  consentStatus: ConsentStatus.given,
  exportedBy: 'asha_worker_001',
);

// Convert to JSON
final jsonString = FhirService().exportBundleToJson(bundle);
```

### ABDM Compliance
- All exports include required ABDM metadata
- Consent management for data sharing
- Audit trails for all exports
- Secure data transmission

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Roadmap

### Phase 1 (Current)
- [x] Core architecture and data models
- [x] Authentication and user management
- [x] Offline storage and sync
- [x] Basic UI and navigation

### Phase 2 (Next)
- [ ] Complete patient registration flow
- [ ] ANC and immunization workflows
- [ ] Reminder and notification system
- [ ] Voice input integration

### Phase 3 (Future)
- [ ] Advanced analytics and reporting
- [ ] ABDM integration
- [ ] Multi-language support
- [ ] Performance optimizations
