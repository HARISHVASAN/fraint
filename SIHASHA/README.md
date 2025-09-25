# SIHASHA Healthcare App

A comprehensive offline-first healthcare mobile application designed for India's rural health system, built with Flutter and Firebase.

## 🏥 Features

### Core Features (Mandatory for SIH)
- **Offline-first architecture** with Hive local storage and Firebase sync
- **Patient Data Management** with registration, medical history, and ANC check-ups
- **Role-based Dashboards** for ASHA Workers and PHC Staff
- **Multilingual Support** (English, Hindi, Tamil)
- **Voice Input** for patient data entry in local languages
- **Security** with Firebase Auth, role-based access, and encrypted local DB

### Bonus Features
- **Analytics Dashboard** with vaccination coverage and health charts
- **Smart Reminders** for checkups and vaccinations
- **Emergency SOS** with GPS location and SMS alerts
- **AI-Assisted Data Entry** with symptom prediction
- **Modern UI/UX** with Material 3 and dark mode support

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Firebase project setup
- Android device/emulator or iOS device/simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd sihasha_healthcare
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication (Phone), Firestore, Storage, and Cloud Messaging
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in `android/app/` and `ios/Runner/` respectively

5. **Run the app**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### Firebase Configuration

1. **Authentication Setup**
   ```bash
   # Enable Phone Authentication in Firebase Console
   # Add your phone number for testing
   ```

2. **Firestore Security Rules**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Users can read/write their own data
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
       
       // ASHA workers can read/write patients in their assigned villages
       match /patients/{patientId} {
         allow read, write: if request.auth != null && 
           (resource.data.registeredBy == request.auth.uid || 
            get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'phc_staff');
       }
       
       // Medical records follow same pattern as patients
       match /medical_records/{recordId} {
         allow read, write: if request.auth != null && 
           (resource.data.recordedBy == request.auth.uid || 
            get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'phc_staff');
       }
       
       // Vaccinations follow same pattern
       match /vaccinations/{vaccinationId} {
         allow read, write: if request.auth != null && 
           (resource.data.administeredBy == request.auth.uid || 
            get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'phc_staff');
       }
     }
   }
   ```

3. **Cloud Messaging Setup**
   ```bash
   # Enable Cloud Messaging in Firebase Console
   # Configure notification channels for Android
   ```

### Environment Configuration

Create a `.env` file in the root directory:
```env
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
FIREBASE_APP_ID=your-app-id
FIREBASE_MESSAGING_SENDER_ID=your-sender-id
```

## 📱 Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/                             # Core functionality
│   ├── constants/                    # App constants and colors
│   ├── errors/                       # Error handling
│   ├── network/                      # Network utilities
│   └── utils/                        # Utility functions
├── data/                             # Data layer
│   ├── models/                       # Data models (Patient, User, etc.)
│   └── repositories/                 # Repository implementations
├── presentation/                     # UI layer
│   ├── pages/                        # Screen pages
│   │   ├── splash_page.dart          # Splash screen
│   │   ├── login_page.dart           # Phone OTP login
│   │   ├── registration_page.dart    # User registration
│   │   ├── dashboard_page.dart       # Main dashboard
│   │   ├── patient_registration_page.dart
│   │   ├── patient_detail_page.dart
│   │   └── settings_page.dart
│   ├── widgets/                      # Reusable widgets
│   │   ├── custom_text_field.dart
│   │   ├── custom_button.dart
│   │   ├── patient_card.dart
│   │   ├── stats_card.dart
│   │   ├── sync_status_indicator.dart
│   │   ├── language_selector.dart
│   │   └── voice_input_button.dart
│   ├── providers/                    # State management
│   │   ├── auth_provider.dart
│   │   ├── patient_provider.dart
│   │   ├── sync_provider.dart
│   │   └── language_provider.dart
│   └── themes/                       # App themes
│       └── app_theme.dart
└── services/                         # External services
    ├── auth/                         # Firebase authentication
    │   └── firebase_auth_service.dart
    ├── database/                     # Hive local database
    │   └── hive_service.dart
    ├── sync/                         # Offline-first sync
    │   └── sync_service.dart
    └── notifications/                # Push notifications
        └── notification_service.dart
```

## 🔐 Security Features

- **Firebase Authentication** with phone OTP
- **Role-based access control** (ASHA Worker vs PHC Staff)
- **Encrypted local database** using Hive with AES encryption
- **Firebase Security Rules** for data access control
- **Secure data sync** with conflict resolution

## 🌐 Multilingual Support

The app supports three languages:
- **English** (en_US)
- **Hindi** (hi_IN) 
- **Tamil** (ta_IN)

To add more languages:
1. Add language code to `AppConstants.supportedLanguages`
2. Add translations to `LanguageProvider`
3. Update `main.dart` supported locales

## 📊 Data Models

### Patient Model
- Basic info (name, age, gender, contact)
- Address details (village, district, state)
- Medical info (blood group, allergies, chronic conditions)
- Pregnancy information (if applicable)
- Emergency contacts
- Sync status

### User Model
- Authentication info
- Role and permissions
- PHC assignment
- Supervisor information

### Medical Record Model
- Patient reference
- Record type (checkup, ANC, emergency)
- Vital signs and diagnosis
- Treatment and medications
- Follow-up requirements

### Vaccination Model
- Patient reference
- Vaccine details and schedule
- Administration info
- Status tracking

## 🔄 Offline-First Architecture

1. **Local Storage**: Hive database with encryption
2. **Sync Service**: Automatic sync when online
3. **Conflict Resolution**: Last-write-wins with timestamps
4. **Emergency Sync**: Priority sync for critical data
5. **Status Indicators**: Visual sync status for users

## 🚨 Emergency Features

- **One-click SOS** button on patient detail page
- **GPS location** capture and SMS sending
- **Emergency contact** notifications
- **Critical data sync** priority

## 📈 Analytics & Reporting

- **Patient statistics** dashboard
- **Vaccination coverage** charts
- **Health trends** analysis
- **Export functionality** (CSV/PDF)

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart

# Run widget tests
flutter test test/widget_test.dart
```

## 📦 Building for Production

### Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

### iOS
```bash
# Build iOS app
flutter build ios --release
```

## 🚀 Deployment

### Firebase Hosting (for web version)
```bash
# Build web version
flutter build web

# Deploy to Firebase Hosting
firebase deploy
```

### Google Play Store
1. Build signed APK/AAB
2. Upload to Google Play Console
3. Configure app details and screenshots
4. Submit for review

### Apple App Store
1. Build iOS app
2. Upload to App Store Connect
3. Configure app metadata
4. Submit for review

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## 🔮 Future Enhancements

- **AI-powered diagnostics** assistance
- **Telemedicine** integration
- **Blockchain** for data integrity
- **IoT device** integration
- **Advanced analytics** with machine learning
- **Multi-tenant** architecture for different states
- **API integration** with government health systems

---

**Built with ❤️ for India's Rural Healthcare System**