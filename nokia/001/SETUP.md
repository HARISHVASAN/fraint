# Miles2Smiles Setup Guide

## Quick Setup

### Option 1: Automated Setup (Recommended)
```bash
npm run setup
```

### Option 2: Manual Setup
```bash
# Install root dependencies
npm install

# Install shared package
cd packages/shared
npm install
cd ../..

# Install UI package
cd packages/ui
npm install
cd ../..

# Install server
cd apps/server
npm install
cd ../..

# Install mobile app
cd apps/mobile
npm install
cd ../..
```

## Environment Variables

Create the following environment files:

### Root `.env`
```bash
NODE_ENV=development
DATABASE_URL=your-supabase-db-url
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-jwt-secret-32-chars-minimum
ENCRYPTION_KEY=your-encryption-key-32-chars-minimum
```

### Mobile App `.env` (apps/mobile/.env)
```bash
EXPO_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key
EXPO_PUBLIC_API_URL=http://localhost:3000
```

### Server `.env` (apps/server/.env)
```bash
NODE_ENV=development
PORT=3000
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
RAZORPAY_KEY_ID=your-razorpay-key-id
RAZORPAY_KEY_SECRET=your-razorpay-key-secret
RAZORPAY_WEBHOOK_SECRET=your-webhook-secret
SENTRY_DSN=your-sentry-dsn
```

## Database Setup

1. Create a Supabase project at https://supabase.com
2. Run the database schema:
```bash
psql -d your-database-url -f database/schema.sql
```

## Running the Application

### Start All Services
```bash
npm run dev
```

### Start Individual Services
```bash
# Mobile app only
npm run dev:mobile

# Server only
npm run dev:server
```

## Troubleshooting

### Common Issues

1. **Workspace protocol error**: Make sure you're using the setup script or installing packages individually
2. **Expo CLI not found**: Install globally with `npm install -g @expo/cli`
3. **Metro bundler issues**: Clear cache with `npx expo start --clear`
4. **TypeScript errors**: Run `npm run type-check` to see detailed errors

### Development Tips

1. Use `npm run lint` to check code quality
2. Use `npm run test` to run tests
3. Use `npm run format` to format code
4. Check the logs in each service directory for detailed error messages

## Next Steps

1. Set up your Supabase project
2. Configure Razorpay for payments
3. Set up Sentry for error monitoring
4. Configure EAS Build for mobile app builds
5. Set up your CI/CD pipeline

For detailed information, see the main [README.md](README.md).

