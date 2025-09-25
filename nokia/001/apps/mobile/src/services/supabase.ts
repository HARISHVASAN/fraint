import { createClient } from '@supabase/supabase-js';
import { Config } from '@miles2smiles/shared';

const supabaseUrl = process.env.EXPO_PUBLIC_SUPABASE_URL || 'https://your-project.supabase.co';
const supabaseAnonKey = process.env.EXPO_PUBLIC_SUPABASE_ANON_KEY || 'your-anon-key';

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: false,
  },
  realtime: {
    params: {
      eventsPerSecond: 10,
    },
  },
});

// Database types
export interface Database {
  public: {
    Tables: {
      users: {
        Row: {
          id: string;
          email?: string;
          phone: string;
          firstName?: string;
          lastName?: string;
          role: 'rider' | 'driver' | 'admin';
          status: 'active' | 'inactive' | 'suspended' | 'pending_verification';
          profileImage?: string;
          dateOfBirth?: string;
          isVerified: boolean;
          isOnboarded: boolean;
          createdAt: string;
          updatedAt: string;
          lastLoginAt?: string;
        };
        Insert: {
          id: string;
          email?: string;
          phone: string;
          firstName?: string;
          lastName?: string;
          role?: 'rider' | 'driver' | 'admin';
          status?: 'active' | 'inactive' | 'suspended' | 'pending_verification';
          profileImage?: string;
          dateOfBirth?: string;
          isVerified?: boolean;
          isOnboarded?: boolean;
          createdAt?: string;
          updatedAt?: string;
          lastLoginAt?: string;
        };
        Update: {
          id?: string;
          email?: string;
          phone?: string;
          firstName?: string;
          lastName?: string;
          role?: 'rider' | 'driver' | 'admin';
          status?: 'active' | 'inactive' | 'suspended' | 'pending_verification';
          profileImage?: string;
          dateOfBirth?: string;
          isVerified?: boolean;
          isOnboarded?: boolean;
          createdAt?: string;
          updatedAt?: string;
          lastLoginAt?: string;
        };
      };
      rides: {
        Row: {
          id: string;
          riderId: string;
          driverId?: string;
          pickupLocation: any;
          dropoffLocation: any;
          status: 'requested' | 'accepted' | 'arrived' | 'started' | 'completed' | 'cancelled' | 'disputed';
          requestedAt: string;
          acceptedAt?: string;
          startedAt?: string;
          completedAt?: string;
          cancelledAt?: string;
          estimatedDuration?: number;
          estimatedDistance?: number;
          actualDuration?: number;
          actualDistance?: number;
          fare: number;
          paymentStatus: 'pending' | 'completed' | 'failed' | 'refunded';
          paymentMethod?: string;
          notes?: string;
          rating?: number;
          feedback?: string;
        };
        Insert: {
          id?: string;
          riderId: string;
          driverId?: string;
          pickupLocation: any;
          dropoffLocation: any;
          status?: 'requested' | 'accepted' | 'arrived' | 'started' | 'completed' | 'cancelled' | 'disputed';
          requestedAt?: string;
          acceptedAt?: string;
          startedAt?: string;
          completedAt?: string;
          cancelledAt?: string;
          estimatedDuration?: number;
          estimatedDistance?: number;
          actualDuration?: number;
          actualDistance?: number;
          fare: number;
          paymentStatus?: 'pending' | 'completed' | 'failed' | 'refunded';
          paymentMethod?: string;
          notes?: string;
          rating?: number;
          feedback?: string;
        };
        Update: {
          id?: string;
          riderId?: string;
          driverId?: string;
          pickupLocation?: any;
          dropoffLocation?: any;
          status?: 'requested' | 'accepted' | 'arrived' | 'started' | 'completed' | 'cancelled' | 'disputed';
          requestedAt?: string;
          acceptedAt?: string;
          startedAt?: string;
          completedAt?: string;
          cancelledAt?: string;
          estimatedDuration?: number;
          estimatedDistance?: number;
          actualDuration?: number;
          actualDistance?: number;
          fare?: number;
          paymentStatus?: 'pending' | 'completed' | 'failed' | 'refunded';
          paymentMethod?: string;
          notes?: string;
          rating?: number;
          feedback?: string;
        };
      };
      drivers: {
        Row: {
          id: string;
          userId: string;
          licenseNumber: string;
          licenseExpiry: string;
          status: 'offline' | 'online' | 'busy' | 'unavailable';
          currentLocation?: any;
          isAvailable: boolean;
          rating: number;
          totalRides: number;
          totalEarnings: number;
          joinedAt: string;
          lastActiveAt?: string;
        };
        Insert: {
          id?: string;
          userId: string;
          licenseNumber: string;
          licenseExpiry: string;
          status?: 'offline' | 'online' | 'busy' | 'unavailable';
          currentLocation?: any;
          isAvailable?: boolean;
          rating?: number;
          totalRides?: number;
          totalEarnings?: number;
          joinedAt?: string;
          lastActiveAt?: string;
        };
        Update: {
          id?: string;
          userId?: string;
          licenseNumber?: string;
          licenseExpiry?: string;
          status?: 'offline' | 'online' | 'busy' | 'unavailable';
          currentLocation?: any;
          isAvailable?: boolean;
          rating?: number;
          totalRides?: number;
          totalEarnings?: number;
          joinedAt?: string;
          lastActiveAt?: string;
        };
      };
      vehicles: {
        Row: {
          id: string;
          driverId: string;
          make: string;
          model: string;
          year: number;
          color: string;
          licensePlate: string;
          vehicleType: 'sedan' | 'suv' | 'hatchback' | 'luxury' | 'bike' | 'auto';
          capacity: number;
          isActive: boolean;
          createdAt: string;
          updatedAt: string;
        };
        Insert: {
          id?: string;
          driverId: string;
          make: string;
          model: string;
          year: number;
          color: string;
          licensePlate: string;
          vehicleType: 'sedan' | 'suv' | 'hatchback' | 'luxury' | 'bike' | 'auto';
          capacity: number;
          isActive?: boolean;
          createdAt?: string;
          updatedAt?: string;
        };
        Update: {
          id?: string;
          driverId?: string;
          make?: string;
          model?: string;
          year?: number;
          color?: string;
          licensePlate?: string;
          vehicleType?: 'sedan' | 'suv' | 'hatchback' | 'luxury' | 'bike' | 'auto';
          capacity?: number;
          isActive?: boolean;
          createdAt?: string;
          updatedAt?: string;
        };
      };
    };
  };
}

