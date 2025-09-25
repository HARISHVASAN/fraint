import { z } from 'zod';

// User Types
export const UserRoleSchema = z.enum(['rider', 'driver', 'admin']);
export type UserRole = z.infer<typeof UserRoleSchema>;

export const UserStatusSchema = z.enum(['active', 'inactive', 'suspended', 'pending_verification']);
export type UserStatus = z.infer<typeof UserStatusSchema>;

export const UserSchema = z.object({
  id: z.string().uuid(),
  email: z.string().email().optional(),
  phone: z.string().min(10).max(15),
  firstName: z.string().min(1).max(50),
  lastName: z.string().min(1).max(50),
  role: UserRoleSchema,
  status: UserStatusSchema,
  profileImage: z.string().url().optional(),
  dateOfBirth: z.string().datetime().optional(),
  isVerified: z.boolean().default(false),
  createdAt: z.string().datetime(),
  updatedAt: z.string().datetime(),
  lastLoginAt: z.string().datetime().optional(),
});

export type User = z.infer<typeof UserSchema>;

// Location Types
export const LocationSchema = z.object({
  latitude: z.number().min(-90).max(90),
  longitude: z.number().min(-180).max(180),
  address: z.string().optional(),
  city: z.string().optional(),
  state: z.string().optional(),
  country: z.string().optional(),
  postalCode: z.string().optional(),
});

export type Location = z.infer<typeof LocationSchema>;

// Ride Types
export const RideStatusSchema = z.enum([
  'requested',
  'accepted',
  'arrived',
  'started',
  'completed',
  'cancelled',
  'disputed'
]);
export type RideStatus = z.infer<typeof RideStatusSchema>;

export const PaymentStatusSchema = z.enum(['pending', 'completed', 'failed', 'refunded']);
export type PaymentStatus = z.infer<typeof PaymentStatusSchema>;

export const RideSchema = z.object({
  id: z.string().uuid(),
  riderId: z.string().uuid(),
  driverId: z.string().uuid().optional(),
  pickupLocation: LocationSchema,
  dropoffLocation: LocationSchema,
  status: RideStatusSchema,
  requestedAt: z.string().datetime(),
  acceptedAt: z.string().datetime().optional(),
  startedAt: z.string().datetime().optional(),
  completedAt: z.string().datetime().optional(),
  cancelledAt: z.string().datetime().optional(),
  estimatedDuration: z.number().positive().optional(), // in minutes
  estimatedDistance: z.number().positive().optional(), // in kilometers
  actualDuration: z.number().positive().optional(), // in minutes
  actualDistance: z.number().positive().optional(), // in kilometers
  fare: z.number().nonnegative(),
  paymentStatus: PaymentStatusSchema,
  paymentMethod: z.string().optional(),
  notes: z.string().max(500).optional(),
  rating: z.number().min(1).max(5).optional(),
  feedback: z.string().max(1000).optional(),
});

export type Ride = z.infer<typeof RideSchema>;

// Driver Types
export const DriverStatusSchema = z.enum(['offline', 'online', 'busy', 'unavailable']);
export type DriverStatus = z.infer<typeof DriverStatusSchema>;

export const VehicleTypeSchema = z.enum(['sedan', 'suv', 'hatchback', 'luxury', 'bike', 'auto']);
export type VehicleType = z.infer<typeof VehicleTypeSchema>;

export const VehicleSchema = z.object({
  id: z.string().uuid(),
  driverId: z.string().uuid(),
  make: z.string().min(1).max(50),
  model: z.string().min(1).max(50),
  year: z.number().int().min(1900).max(new Date().getFullYear() + 1),
  color: z.string().min(1).max(30),
  licensePlate: z.string().min(1).max(20),
  vehicleType: VehicleTypeSchema,
  capacity: z.number().int().min(1).max(8),
  isActive: z.boolean().default(true),
  createdAt: z.string().datetime(),
  updatedAt: z.string().datetime(),
});

export type Vehicle = z.infer<typeof VehicleSchema>;

export const DriverSchema = z.object({
  id: z.string().uuid(),
  userId: z.string().uuid(),
  licenseNumber: z.string().min(1).max(50),
  licenseExpiry: z.string().datetime(),
  status: DriverStatusSchema,
  currentLocation: LocationSchema.optional(),
  isAvailable: z.boolean().default(false),
  rating: z.number().min(0).max(5).default(0),
  totalRides: z.number().int().nonnegative().default(0),
  totalEarnings: z.number().nonnegative().default(0),
  joinedAt: z.string().datetime(),
  lastActiveAt: z.string().datetime().optional(),
  vehicle: VehicleSchema.optional(),
});

export type Driver = z.infer<typeof DriverSchema>;

// Payment Types
export const PaymentMethodSchema = z.enum(['card', 'wallet', 'upi', 'netbanking', 'cash']);
export type PaymentMethod = z.infer<typeof PaymentMethodSchema>;

export const TransactionSchema = z.object({
  id: z.string().uuid(),
  userId: z.string().uuid(),
  rideId: z.string().uuid().optional(),
  amount: z.number().nonnegative(),
  currency: z.string().length(3).default('INR'),
  paymentMethod: PaymentMethodSchema,
  status: PaymentStatusSchema,
  gatewayTransactionId: z.string().optional(),
  gatewayResponse: z.record(z.any()).optional(),
  createdAt: z.string().datetime(),
  updatedAt: z.string().datetime(),
});

export type Transaction = z.infer<typeof TransactionSchema>;

// Notification Types
export const NotificationTypeSchema = z.enum([
  'ride_request',
  'ride_accepted',
  'ride_started',
  'ride_completed',
  'ride_cancelled',
  'payment_success',
  'payment_failed',
  'driver_nearby',
  'promotion',
  'system_alert'
]);
export type NotificationType = z.infer<typeof NotificationTypeSchema>;

export const NotificationSchema = z.object({
  id: z.string().uuid(),
  userId: z.string().uuid(),
  type: NotificationTypeSchema,
  title: z.string().min(1).max(100),
  message: z.string().min(1).max(500),
  data: z.record(z.any()).optional(),
  isRead: z.boolean().default(false),
  createdAt: z.string().datetime(),
});

export type Notification = z.infer<typeof NotificationSchema>;

// API Response Types
export const ApiResponseSchema = z.object({
  success: z.boolean(),
  message: z.string().optional(),
  data: z.any().optional(),
  error: z.string().optional(),
  timestamp: z.string().datetime(),
});

export type ApiResponse<T = any> = {
  success: boolean;
  message?: string;
  data?: T;
  error?: string;
  timestamp: string;
};

// Error Types
export const AppErrorSchema = z.object({
  code: z.string(),
  message: z.string(),
  details: z.record(z.any()).optional(),
  stack: z.string().optional(),
});

export type AppError = z.infer<typeof AppErrorSchema>;

// Environment Types
export const EnvironmentSchema = z.enum(['development', 'staging', 'production']);
export type Environment = z.infer<typeof EnvironmentSchema>;

// Configuration Types
export const DatabaseConfigSchema = z.object({
  url: z.string().url(),
  maxConnections: z.number().int().positive().default(10),
  ssl: z.boolean().default(true),
});

export const RedisConfigSchema = z.object({
  url: z.string().url(),
  password: z.string().optional(),
  db: z.number().int().nonnegative().default(0),
});

export const SupabaseConfigSchema = z.object({
  url: z.string().url(),
  anonKey: z.string().min(1),
  serviceRoleKey: z.string().min(1),
});

export const RazorpayConfigSchema = z.object({
  keyId: z.string().min(1),
  keySecret: z.string().min(1),
  webhookSecret: z.string().min(1),
});

export const ConfigSchema = z.object({
  environment: EnvironmentSchema,
  port: z.number().int().positive().default(3000),
  database: DatabaseConfigSchema,
  redis: RedisConfigSchema,
  supabase: SupabaseConfigSchema,
  razorpay: RazorpayConfigSchema,
  jwtSecret: z.string().min(32),
  encryptionKey: z.string().min(32),
});

export type Config = z.infer<typeof ConfigSchema>;

// Export all schemas for validation
export const schemas = {
  UserRoleSchema,
  UserStatusSchema,
  UserSchema,
  LocationSchema,
  RideStatusSchema,
  PaymentStatusSchema,
  RideSchema,
  DriverStatusSchema,
  VehicleTypeSchema,
  VehicleSchema,
  DriverSchema,
  PaymentMethodSchema,
  TransactionSchema,
  NotificationTypeSchema,
  NotificationSchema,
  ApiResponseSchema,
  AppErrorSchema,
  EnvironmentSchema,
  DatabaseConfigSchema,
  RedisConfigSchema,
  SupabaseConfigSchema,
  RazorpayConfigSchema,
  ConfigSchema,
};

