// App Configuration
export const APP_CONFIG = {
  NAME: 'Miles2Smiles',
  VERSION: '1.0.0',
  DESCRIPTION: 'Production-grade ride-sharing app',
  SUPPORT_EMAIL: 'support@miles2smiles.com',
  SUPPORT_PHONE: '+91-8000000000',
} as const;

// API Configuration
export const API_CONFIG = {
  BASE_URL: process.env.NODE_ENV === 'production' 
    ? 'https://api.miles2smiles.com' 
    : 'http://localhost:3000',
  TIMEOUT: 30000, // 30 seconds
  RETRY_ATTEMPTS: 3,
  RETRY_DELAY: 1000, // 1 second
} as const;

// Database Configuration
export const DATABASE_CONFIG = {
  MAX_CONNECTIONS: 10,
  CONNECTION_TIMEOUT: 30000,
  QUERY_TIMEOUT: 30000,
  SSL_ENABLED: true,
} as const;

// Redis Configuration
export const REDIS_CONFIG = {
  DEFAULT_TTL: 3600, // 1 hour
  SESSION_TTL: 86400, // 24 hours
  CACHE_TTL: 300, // 5 minutes
} as const;

// Authentication Configuration
export const AUTH_CONFIG = {
  JWT_EXPIRY: '7d',
  REFRESH_TOKEN_EXPIRY: '30d',
  OTP_EXPIRY: 300, // 5 minutes
  MAX_LOGIN_ATTEMPTS: 5,
  LOCKOUT_DURATION: 900, // 15 minutes
  PASSWORD_MIN_LENGTH: 8,
  SESSION_TIMEOUT: 86400, // 24 hours
} as const;

// Ride Configuration
export const RIDE_CONFIG = {
  MAX_DISTANCE_KM: 100,
  MIN_DISTANCE_KM: 0.5,
  MAX_WAIT_TIME_MINUTES: 10,
  AUTO_CANCEL_TIME_MINUTES: 5,
  BASE_FARE: 50,
  PER_KM_RATE: 12,
  PER_MINUTE_RATE: 2,
  SURGE_MULTIPLIER_MAX: 3.0,
  DRIVER_SEARCH_RADIUS_KM: 5,
  MAX_RIDERS_PER_RIDE: 4,
} as const;

// Payment Configuration
export const PAYMENT_CONFIG = {
  CURRENCY: 'INR',
  MIN_AMOUNT: 1,
  MAX_AMOUNT: 10000,
  REFUND_WINDOW_HOURS: 24,
  PAYMENT_TIMEOUT_MINUTES: 10,
  COMMISSION_PERCENTAGE: 15,
  DRIVER_PAYOUT_DELAY_HOURS: 24,
} as const;

// Notification Configuration
export const NOTIFICATION_CONFIG = {
  PUSH_NOTIFICATION_ENABLED: true,
  SMS_NOTIFICATION_ENABLED: true,
  EMAIL_NOTIFICATION_ENABLED: true,
  MAX_NOTIFICATIONS_PER_USER: 100,
  NOTIFICATION_RETENTION_DAYS: 30,
} as const;

// File Upload Configuration
export const FILE_CONFIG = {
  MAX_FILE_SIZE: 5 * 1024 * 1024, // 5MB
  ALLOWED_IMAGE_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
  ALLOWED_DOCUMENT_TYPES: ['application/pdf', 'image/jpeg', 'image/png'],
  PROFILE_IMAGE_SIZE: 512 * 512,
  DOCUMENT_MAX_SIZE: 2 * 1024 * 1024, // 2MB
} as const;

// Rate Limiting Configuration
export const RATE_LIMIT_CONFIG = {
  WINDOW_MS: 15 * 60 * 1000, // 15 minutes
  MAX_REQUESTS: 100,
  LOGIN_MAX_REQUESTS: 5,
  OTP_MAX_REQUESTS: 3,
  PAYMENT_MAX_REQUESTS: 10,
} as const;

// Error Codes
export const ERROR_CODES = {
  // Authentication Errors
  INVALID_CREDENTIALS: 'INVALID_CREDENTIALS',
  TOKEN_EXPIRED: 'TOKEN_EXPIRED',
  TOKEN_INVALID: 'TOKEN_INVALID',
  ACCOUNT_LOCKED: 'ACCOUNT_LOCKED',
  ACCOUNT_NOT_VERIFIED: 'ACCOUNT_NOT_VERIFIED',
  
  // User Errors
  USER_NOT_FOUND: 'USER_NOT_FOUND',
  USER_ALREADY_EXISTS: 'USER_ALREADY_EXISTS',
  INVALID_PHONE_NUMBER: 'INVALID_PHONE_NUMBER',
  INVALID_EMAIL: 'INVALID_EMAIL',
  
  // Ride Errors
  RIDE_NOT_FOUND: 'RIDE_NOT_FOUND',
  RIDE_ALREADY_ACCEPTED: 'RIDE_ALREADY_ACCEPTED',
  RIDE_CANCELLED: 'RIDE_CANCELLED',
  NO_DRIVERS_AVAILABLE: 'NO_DRIVERS_AVAILABLE',
  INVALID_LOCATION: 'INVALID_LOCATION',
  DISTANCE_TOO_FAR: 'DISTANCE_TOO_FAR',
  
  // Payment Errors
  PAYMENT_FAILED: 'PAYMENT_FAILED',
  INSUFFICIENT_BALANCE: 'INSUFFICIENT_BALANCE',
  PAYMENT_TIMEOUT: 'PAYMENT_TIMEOUT',
  REFUND_FAILED: 'REFUND_FAILED',
  
  // Driver Errors
  DRIVER_NOT_FOUND: 'DRIVER_NOT_FOUND',
  DRIVER_NOT_AVAILABLE: 'DRIVER_NOT_AVAILABLE',
  VEHICLE_NOT_FOUND: 'VEHICLE_NOT_FOUND',
  LICENSE_EXPIRED: 'LICENSE_EXPIRED',
  
  // System Errors
  INTERNAL_SERVER_ERROR: 'INTERNAL_SERVER_ERROR',
  SERVICE_UNAVAILABLE: 'SERVICE_UNAVAILABLE',
  RATE_LIMIT_EXCEEDED: 'RATE_LIMIT_EXCEEDED',
  VALIDATION_ERROR: 'VALIDATION_ERROR',
  NETWORK_ERROR: 'NETWORK_ERROR',
} as const;

// Success Messages
export const SUCCESS_MESSAGES = {
  USER_CREATED: 'User created successfully',
  USER_UPDATED: 'User updated successfully',
  LOGIN_SUCCESS: 'Login successful',
  LOGOUT_SUCCESS: 'Logout successful',
  RIDE_REQUESTED: 'Ride requested successfully',
  RIDE_ACCEPTED: 'Ride accepted successfully',
  RIDE_COMPLETED: 'Ride completed successfully',
  PAYMENT_SUCCESS: 'Payment successful',
  PROFILE_UPDATED: 'Profile updated successfully',
  PASSWORD_CHANGED: 'Password changed successfully',
  OTP_SENT: 'OTP sent successfully',
  OTP_VERIFIED: 'OTP verified successfully',
} as const;

// Vehicle Types
export const VEHICLE_TYPES = {
  SEDAN: 'sedan',
  SUV: 'suv',
  HATCHBACK: 'hatchback',
  LUXURY: 'luxury',
  BIKE: 'bike',
  AUTO: 'auto',
} as const;

// User Roles
export const USER_ROLES = {
  RIDER: 'rider',
  DRIVER: 'driver',
  ADMIN: 'admin',
} as const;

// Ride Status
export const RIDE_STATUS = {
  REQUESTED: 'requested',
  ACCEPTED: 'accepted',
  ARRIVED: 'arrived',
  STARTED: 'started',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
  DISPUTED: 'disputed',
} as const;

// Driver Status
export const DRIVER_STATUS = {
  OFFLINE: 'offline',
  ONLINE: 'online',
  BUSY: 'busy',
  UNAVAILABLE: 'unavailable',
} as const;

// Payment Methods
export const PAYMENT_METHODS = {
  CARD: 'card',
  WALLET: 'wallet',
  UPI: 'upi',
  NETBANKING: 'netbanking',
  CASH: 'cash',
} as const;

// Notification Types
export const NOTIFICATION_TYPES = {
  RIDE_REQUEST: 'ride_request',
  RIDE_ACCEPTED: 'ride_accepted',
  RIDE_STARTED: 'ride_started',
  RIDE_COMPLETED: 'ride_completed',
  RIDE_CANCELLED: 'ride_cancelled',
  PAYMENT_SUCCESS: 'payment_success',
  PAYMENT_FAILED: 'payment_failed',
  DRIVER_NEARBY: 'driver_nearby',
  PROMOTION: 'promotion',
  SYSTEM_ALERT: 'system_alert',
} as const;

// Environment Variables
export const ENV_VARS = {
  NODE_ENV: 'NODE_ENV',
  PORT: 'PORT',
  DATABASE_URL: 'DATABASE_URL',
  REDIS_URL: 'REDIS_URL',
  SUPABASE_URL: 'SUPABASE_URL',
  SUPABASE_ANON_KEY: 'SUPABASE_ANON_KEY',
  SUPABASE_SERVICE_ROLE_KEY: 'SUPABASE_SERVICE_ROLE_KEY',
  JWT_SECRET: 'JWT_SECRET',
  ENCRYPTION_KEY: 'ENCRYPTION_KEY',
  RAZORPAY_KEY_ID: 'RAZORPAY_KEY_ID',
  RAZORPAY_KEY_SECRET: 'RAZORPAY_KEY_SECRET',
  RAZORPAY_WEBHOOK_SECRET: 'RAZORPAY_WEBHOOK_SECRET',
  SENTRY_DSN: 'SENTRY_DSN',
  FIREBASE_PROJECT_ID: 'FIREBASE_PROJECT_ID',
  FIREBASE_PRIVATE_KEY: 'FIREBASE_PRIVATE_KEY',
  FIREBASE_CLIENT_EMAIL: 'FIREBASE_CLIENT_EMAIL',
} as const;

// Regex Patterns
export const REGEX_PATTERNS = {
  PHONE_NUMBER: /^(\+91|91)?[6-9]\d{9}$/,
  EMAIL: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
  PASSWORD: /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/,
  LICENSE_PLATE: /^[A-Z]{2}[0-9]{2}[A-Z]{2}[0-9]{4}$/,
  PAN_CARD: /^[A-Z]{5}[0-9]{4}[A-Z]{1}$/,
  AADHAAR: /^[0-9]{12}$/,
} as const;

// HTTP Status Codes
export const HTTP_STATUS = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  UNPROCESSABLE_ENTITY: 422,
  TOO_MANY_REQUESTS: 429,
  INTERNAL_SERVER_ERROR: 500,
  SERVICE_UNAVAILABLE: 503,
} as const;

// Cache Keys
export const CACHE_KEYS = {
  USER_PROFILE: 'user:profile:',
  DRIVER_LOCATION: 'driver:location:',
  RIDE_STATUS: 'ride:status:',
  NEARBY_DRIVERS: 'nearby:drivers:',
  SURGE_PRICING: 'surge:pricing:',
  APP_CONFIG: 'app:config',
} as const;

// WebSocket Events
export const WS_EVENTS = {
  // Client to Server
  JOIN_ROOM: 'join_room',
  LEAVE_ROOM: 'leave_room',
  LOCATION_UPDATE: 'location_update',
  RIDE_REQUEST: 'ride_request',
  RIDE_ACCEPT: 'ride_accept',
  RIDE_CANCEL: 'ride_cancel',
  
  // Server to Client
  DRIVER_LOCATION: 'driver_location',
  RIDE_STATUS_UPDATE: 'ride_status_update',
  PAYMENT_UPDATE: 'payment_update',
  NOTIFICATION: 'notification',
  ERROR: 'error',
} as const;

// Feature Flags
export const FEATURE_FLAGS = {
  SURGE_PRICING: 'surge_pricing',
  MULTI_STOP_RIDES: 'multi_stop_rides',
  SCHEDULED_RIDES: 'scheduled_rides',
  RIDE_SHARING: 'ride_sharing',
  CASH_PAYMENTS: 'cash_payments',
  DRIVER_INCENTIVES: 'driver_incentives',
  PROMOTIONAL_OFFERS: 'promotional_offers',
} as const;

