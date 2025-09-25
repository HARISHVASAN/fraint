# Miles2Smiles 🚗💨

A production-grade ride-sharing application built with enterprise-level standards, performance optimization, comprehensive testing, error monitoring, and scalable architecture.

## 🏗️ Architecture Overview

Miles2Smiles is built as a monorepo with the following structure:

```
miles2smiles/
├── apps/
│   ├── mobile/          # React Native mobile app (Expo)
│   └── server/          # Node.js backend server
├── packages/
│   ├── shared/          # Shared types, utilities, constants
│   └── ui/              # Tamagui design system components
├── database/            # Database schema and migrations
└── docs/               # Documentation
```

## 🚀 Key Features

### Mobile App (React Native + Expo)
- **Performance Optimized**: 60fps animations, lazy loading, bundle optimization
- **Design System**: Tamagui-based components with dark/light themes
- **Authentication**: Supabase Auth with phone OTP and biometric support
- **Real-time Features**: Live location tracking, WebSocket connections
- **Offline Support**: Data caching and sync mechanisms
- **Accessibility**: WCAG 2.1 AA compliance

### Backend (Node.js + Express)
- **Scalable Architecture**: Microservices-ready design
- **Database**: Supabase with PostGIS for geospatial queries
- **Real-time**: WebSocket support for live updates
- **Security**: Rate limiting, input validation, OWASP compliance
- **Monitoring**: Comprehensive logging and error tracking

### Payment Integration
- **Razorpay Integration**: PCI-compliant payment processing
- **Multiple Methods**: Card, UPI, Net Banking, Wallet, Cash
- **Fraud Detection**: Built-in security measures
- **Financial Reporting**: Transaction reconciliation and audit trails

## 🛠️ Technology Stack

### Frontend
- **React Native** with Expo (development builds)
- **TypeScript** (strict mode)
- **Tamagui** (design system)
- **Expo Router** (navigation)
- **React Query** (state management)
- **React Native Maps** (mapping)
- **React Native Reanimated** (animations)

### Backend
- **Node.js** with Express
- **TypeScript** (strict mode)
- **Supabase** (database + auth)
- **PostGIS** (geospatial queries)
- **Redis** (caching)
- **Socket.io** (WebSocket)
- **Razorpay** (payments)
- **Winston** (logging)

### DevOps & Testing
- **Jest** (unit testing)
- **Detox** (E2E testing)
- **ESLint + Prettier** (code quality)
- **Husky** (git hooks)
- **EAS Build** (mobile builds)
- **GitHub Actions** (CI/CD)
- **Sentry** (error monitoring)

## 📋 Prerequisites

- Node.js 18+ 
- npm 9+
- Expo CLI
- Supabase account
- Razorpay account
- Redis server
- iOS Simulator (for iOS development)
- Android Studio (for Android development)

## 🚀 Quick Start

### 1. Clone and Install

```bash
git clone https://github.com/your-org/miles2smiles.git
cd miles2smiles
npm install
```

### 2. Environment Setup

Create environment files:

```bash
# Root .env
NODE_ENV=development
DATABASE_URL=your-supabase-db-url
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-jwt-secret
ENCRYPTION_KEY=your-encryption-key

# apps/mobile/.env
EXPO_PUBLIC_SUPABASE_URL=your-supabase-url
EXPO_PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key
EXPO_PUBLIC_API_URL=http://localhost:3000

# apps/server/.env
SUPABASE_URL=your-supabase-url
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
RAZORPAY_KEY_ID=your-razorpay-key-id
RAZORPAY_KEY_SECRET=your-razorpay-key-secret
SENTRY_DSN=your-sentry-dsn
```

### 3. Database Setup

```bash
# Run database migrations
psql -d your-database -f database/schema.sql
```

### 4. Start Development

```bash
# Start all services
npm run dev

# Or start individually
npm run dev:mobile    # Mobile app
npm run dev:server    # Backend server
```

### 5. Build for Production

```bash
# Build mobile app
npm run build:mobile

# Build server
npm run build:server

# Build everything
npm run build
```

## 🧪 Testing

### Unit Tests
```bash
npm run test
```

### E2E Tests
```bash
npm run test:e2e
```

### Coverage Report
```bash
npm run test:coverage
```

## 📱 Mobile App Development

### Expo Development Build
```bash
cd apps/mobile
npx expo install --fix
npx expo start --dev-client
```

### EAS Build
```bash
# Development build
eas build --profile development

# Production build
eas build --profile production
```

### App Store Deployment
```bash
# Submit to app stores
eas submit --platform all
```

## 🔧 Backend Development

### Server Development
```bash
cd apps/server
npm run dev
```

### Database Operations
```bash
# Run migrations
npm run db:migrate

# Seed data
npm run db:seed

# Reset database
npm run db:reset
```

## 🏗️ Architecture Decisions

### Monorepo Structure
- **Shared packages**: Common types, utilities, and UI components
- **Workspace management**: Turbo for build orchestration
- **Type safety**: Strict TypeScript across all packages

### Performance Optimizations
- **Bundle splitting**: Code splitting for optimal loading
- **Image optimization**: WebP format with lazy loading
- **Memory management**: Proper cleanup and garbage collection
- **Caching strategies**: Redis for server-side, AsyncStorage for mobile

### Security Measures
- **Authentication**: Supabase Auth with JWT tokens
- **Authorization**: Row Level Security (RLS) policies
- **Input validation**: Zod schemas for type-safe validation
- **Rate limiting**: Express rate limiting middleware
- **Security headers**: Helmet.js for security headers

## 📊 Monitoring & Analytics

### Error Tracking
- **Sentry**: Real-time error monitoring and alerting
- **Performance monitoring**: APM with custom metrics
- **User feedback**: In-app crash reporting

### Analytics
- **User behavior**: Custom event tracking
- **Performance metrics**: Core Web Vitals
- **Business intelligence**: Revenue and usage analytics

## 🚀 Deployment

### Mobile App (EAS Build)
```bash
# Configure EAS
eas build:configure

# Build for production
eas build --platform all --profile production

# Submit to stores
eas submit --platform all
```

### Backend Server
```bash
# Docker deployment
docker build -t miles2smiles/server .
docker run -p 3000:3000 miles2smiles/server

# Or deploy to your preferred cloud provider
```

## 📚 API Documentation

### Authentication Endpoints
- `POST /api/auth/login` - Phone number login
- `POST /api/auth/verify-otp` - Verify OTP
- `POST /api/auth/refresh` - Refresh token
- `POST /api/auth/logout` - Logout

### Ride Endpoints
- `POST /api/rides` - Request a ride
- `GET /api/rides` - Get user rides
- `PUT /api/rides/:id` - Update ride status
- `DELETE /api/rides/:id` - Cancel ride

### Driver Endpoints
- `GET /api/drivers/nearby` - Find nearby drivers
- `POST /api/drivers/location` - Update driver location
- `GET /api/drivers/profile` - Get driver profile

### Payment Endpoints
- `POST /api/payments/create-order` - Create payment order
- `POST /api/payments/verify` - Verify payment
- `POST /api/payments/refund` - Process refund

## 🔒 Security

### Data Protection
- **Encryption**: AES-256 for sensitive data
- **Secure storage**: Keychain/Keystore for mobile
- **HTTPS**: TLS 1.3 for all communications
- **Input sanitization**: XSS and injection prevention

### Compliance
- **GDPR**: Data privacy and user rights
- **PCI DSS**: Payment card industry compliance
- **OWASP**: Mobile security best practices

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow TypeScript strict mode
- Write comprehensive tests (90%+ coverage)
- Use conventional commits
- Follow the established code style
- Update documentation as needed

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- **Documentation**: [docs.miles2smiles.com](https://docs.miles2smiles.com)
- **Issues**: [GitHub Issues](https://github.com/your-org/miles2smiles/issues)
- **Discussions**: [GitHub Discussions](https://github.com/your-org/miles2smiles/discussions)
- **Email**: support@miles2smiles.com

## 🎯 Roadmap

### Phase 1 (Current)
- [x] Core ride-sharing functionality
- [x] Payment integration
- [x] Real-time tracking
- [x] Basic analytics

### Phase 2 (Next)
- [ ] Driver incentives program
- [ ] Scheduled rides
- [ ] Multi-stop rides
- [ ] Advanced analytics dashboard

### Phase 3 (Future)
- [ ] AI-powered matching
- [ ] Electric vehicle support
- [ ] Carpooling features
- [ ] International expansion

---

Built with ❤️ by the Miles2Smiles team

