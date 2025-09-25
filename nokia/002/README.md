# Miles2Smiles - Ride Sharing App

A production-grade Flutter ride-sharing app connecting solo riders and nearby passengers with OTP login, live map matching, optimized pickups, in-app payments, and push notifications.

## Architecture

- **Frontend**: Flutter with Material 3, Riverpod state management, clean architecture
- **Backend**: Node.js + Express + TypeScript for payments and notifications
- **Database**: Supabase Postgres with PostGIS for geospatial queries
- **Maps**: Google Maps SDK with Directions API
- **Payments**: Razorpay integration
- **Notifications**: Firebase Cloud Messaging (FCM)

## Project Structure

```
├── apps/
│   ├── mobile/          # Flutter app
│   └── server/          # Node.js + Express server
├── packages/
│   └── shared/          # Shared types and schemas
├── scripts/             # CI/CD and build scripts
└── docs/               # Documentation
```

## Getting Started

### Prerequisites

- Flutter SDK (stable channel)
- Node.js 18+
- Supabase account
- Google Maps API key
- Razorpay account
- Firebase project for FCM

### Setup

1. Clone the repository
2. Install dependencies:
   ```bash
   # Flutter app
   cd apps/mobile
   flutter pub get
   
   # Server
   cd apps/server
   npm install
   ```

3. Configure environment variables (see respective README files)

## Features

- **Authentication**: Phone OTP with Supabase Auth
- **Maps & Routing**: Google Maps with real-time routing
- **Ride Matching**: PostGIS-powered proximity matching
- **Payments**: Razorpay integration with webhook handling
- **Notifications**: FCM for trip updates
- **Performance**: 60/120 Hz animations, optimized rendering

## Testing

- Unit tests: `flutter test`
- Widget tests: `flutter test test/widget_test.dart`
- Integration tests: `flutter test integration_test/`
- Coverage target: 85%+

## Security

- OWASP Mobile best practices
- Secure token storage
- Input validation
- TLS pinning support

## License

MIT License

