import dotenv from 'dotenv';
import { Config, ConfigSchema, EnvironmentSchema } from '@miles2smiles/shared';

// Load environment variables
dotenv.config();

// Validate environment variables
const validateConfig = (): Config => {
  const config = {
    environment: (process.env.NODE_ENV as any) || 'development',
    port: parseInt(process.env.PORT || '3000', 10),
    database: {
      url: process.env.DATABASE_URL || '',
      maxConnections: parseInt(process.env.DB_MAX_CONNECTIONS || '10', 10),
      ssl: process.env.DB_SSL === 'true',
    },
    redis: {
      url: process.env.REDIS_URL || 'redis://localhost:6379',
      password: process.env.REDIS_PASSWORD,
      db: parseInt(process.env.REDIS_DB || '0', 10),
    },
    supabase: {
      url: process.env.SUPABASE_URL || '',
      anonKey: process.env.SUPABASE_ANON_KEY || '',
      serviceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY || '',
    },
    razorpay: {
      keyId: process.env.RAZORPAY_KEY_ID || '',
      keySecret: process.env.RAZORPAY_KEY_SECRET || '',
      webhookSecret: process.env.RAZORPAY_WEBHOOK_SECRET || '',
    },
    jwtSecret: process.env.JWT_SECRET || '',
    encryptionKey: process.env.ENCRYPTION_KEY || '',
  };

  // Validate configuration
  const result = ConfigSchema.safeParse(config);
  
  if (!result.success) {
    console.error('Configuration validation failed:', result.error);
    process.exit(1);
  }

  return result.data;
};

export const config = validateConfig();

// Additional configuration constants
export const constants = {
  // JWT Configuration
  JWT_EXPIRY: '7d',
  REFRESH_TOKEN_EXPIRY: '30d',
  
  // Rate Limiting
  RATE_LIMIT_WINDOW_MS: 15 * 60 * 1000, // 15 minutes
  RATE_LIMIT_MAX_REQUESTS: 100,
  
  // File Upload
  MAX_FILE_SIZE: 5 * 1024 * 1024, // 5MB
  ALLOWED_IMAGE_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
  
  // Pagination
  DEFAULT_PAGE_SIZE: 20,
  MAX_PAGE_SIZE: 100,
  
  // Cache TTL
  CACHE_TTL: {
    USER_PROFILE: 300, // 5 minutes
    DRIVER_LOCATION: 60, // 1 minute
    RIDE_STATUS: 30, // 30 seconds
    NEARBY_DRIVERS: 60, // 1 minute
  },
  
  // WebSocket
  WS_HEARTBEAT_INTERVAL: 30000, // 30 seconds
  WS_CONNECTION_TIMEOUT: 60000, // 1 minute
  
  // Ride Configuration
  RIDE_CONFIG: {
    MAX_DISTANCE_KM: 100,
    MIN_DISTANCE_KM: 0.5,
    MAX_WAIT_TIME_MINUTES: 10,
    AUTO_CANCEL_TIME_MINUTES: 5,
    DRIVER_SEARCH_RADIUS_KM: 5,
  },
  
  // Payment Configuration
  PAYMENT_CONFIG: {
    CURRENCY: 'INR',
    MIN_AMOUNT: 1,
    MAX_AMOUNT: 10000,
    COMMISSION_PERCENTAGE: 15,
  },
  
  // Notification Configuration
  NOTIFICATION_CONFIG: {
    PUSH_ENABLED: true,
    SMS_ENABLED: true,
    EMAIL_ENABLED: true,
  },
} as const;

