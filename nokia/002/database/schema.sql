-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create custom types
CREATE TYPE user_role AS ENUM ('rider', 'driver', 'both');
CREATE TYPE ride_status AS ENUM ('active', 'completed', 'cancelled');
CREATE TYPE match_status AS ENUM ('pending', 'accepted', 'rejected', 'expired');
CREATE TYPE payment_status AS ENUM ('pending', 'completed', 'failed', 'refunded');
CREATE TYPE trip_status AS ENUM ('requested', 'confirmed', 'in_progress', 'completed', 'cancelled');

-- Profiles table
CREATE TABLE profiles (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255),
    profile_image_url TEXT,
    date_of_birth DATE,
    gender VARCHAR(10),
    is_verified BOOLEAN DEFAULT FALSE,
    is_driver BOOLEAN DEFAULT FALSE,
    user_role user_role DEFAULT 'rider',
    rating DECIMAL(3,2) DEFAULT 0.0,
    total_rides INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Vehicles table
CREATE TABLE vehicles (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    driver_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year INTEGER NOT NULL,
    color VARCHAR(20) NOT NULL,
    license_plate VARCHAR(20) NOT NULL UNIQUE,
    capacity INTEGER NOT NULL DEFAULT 4,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rides table
CREATE TABLE rides (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    driver_id UUID REFERENCES profiles(id) NOT NULL,
    vehicle_id UUID REFERENCES vehicles(id) NOT NULL,
    origin_name VARCHAR(255) NOT NULL,
    origin_location GEOGRAPHY(POINT, 4326) NOT NULL,
    destination_name VARCHAR(255) NOT NULL,
    destination_location GEOGRAPHY(POINT, 4326) NOT NULL,
    departure_time TIMESTAMP WITH TIME ZONE NOT NULL,
    arrival_time TIMESTAMP WITH TIME ZONE,
    price_per_seat DECIMAL(10,2) NOT NULL,
    available_seats INTEGER NOT NULL,
    total_seats INTEGER NOT NULL,
    status ride_status DEFAULT 'active',
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Ride requests table
CREATE TABLE ride_requests (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    rider_id UUID REFERENCES profiles(id) NOT NULL,
    ride_id UUID REFERENCES rides(id) NOT NULL,
    pickup_location GEOGRAPHY(POINT, 4326) NOT NULL,
    dropoff_location GEOGRAPHY(POINT, 4326) NOT NULL,
    requested_seats INTEGER DEFAULT 1,
    status match_status DEFAULT 'pending',
    message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Matches table
CREATE TABLE matches (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    ride_id UUID REFERENCES rides(id) NOT NULL,
    rider_id UUID REFERENCES profiles(id) NOT NULL,
    driver_id UUID REFERENCES profiles(id) NOT NULL,
    ride_request_id UUID REFERENCES ride_requests(id) NOT NULL,
    status match_status DEFAULT 'pending',
    matched_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Trips table
CREATE TABLE trips (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    ride_id UUID REFERENCES rides(id) NOT NULL,
    rider_id UUID REFERENCES profiles(id) NOT NULL,
    driver_id UUID REFERENCES profiles(id) NOT NULL,
    match_id UUID REFERENCES matches(id) NOT NULL,
    pickup_location GEOGRAPHY(POINT, 4326) NOT NULL,
    dropoff_location GEOGRAPHY(POINT, 4326) NOT NULL,
    pickup_time TIMESTAMP WITH TIME ZONE,
    dropoff_time TIMESTAMP WITH TIME ZONE,
    fare DECIMAL(10,2) NOT NULL,
    status trip_status DEFAULT 'requested',
    distance_km DECIMAL(8,2),
    duration_minutes INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Payments table
CREATE TABLE payments (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    trip_id UUID REFERENCES trips(id) NOT NULL,
    rider_id UUID REFERENCES profiles(id) NOT NULL,
    driver_id UUID REFERENCES profiles(id) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'INR',
    razorpay_order_id VARCHAR(255),
    razorpay_payment_id VARCHAR(255),
    razorpay_signature VARCHAR(255),
    status payment_status DEFAULT 'pending',
    payment_method VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Ratings table
CREATE TABLE ratings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    trip_id UUID REFERENCES trips(id) NOT NULL,
    rater_id UUID REFERENCES profiles(id) NOT NULL,
    ratee_id UUID REFERENCES profiles(id) NOT NULL,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5) NOT NULL,
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Notifications table
CREATE TABLE notifications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES profiles(id) NOT NULL,
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    data JSONB,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_rides_origin_location ON rides USING GIST (origin_location);
CREATE INDEX idx_rides_destination_location ON rides USING GIST (destination_location);
CREATE INDEX idx_rides_departure_time ON rides (departure_time);
CREATE INDEX idx_rides_status ON rides (status);
CREATE INDEX idx_rides_driver_id ON rides (driver_id);

CREATE INDEX idx_ride_requests_pickup_location ON ride_requests USING GIST (pickup_location);
CREATE INDEX idx_ride_requests_dropoff_location ON ride_requests USING GIST (dropoff_location);
CREATE INDEX idx_ride_requests_rider_id ON ride_requests (rider_id);
CREATE INDEX idx_ride_requests_ride_id ON ride_requests (ride_id);

CREATE INDEX idx_matches_ride_id ON matches (ride_id);
CREATE INDEX idx_matches_rider_id ON matches (rider_id);
CREATE INDEX idx_matches_status ON matches (status);
CREATE INDEX idx_matches_expires_at ON matches (expires_at);

CREATE INDEX idx_trips_rider_id ON trips (rider_id);
CREATE INDEX idx_trips_driver_id ON trips (driver_id);
CREATE INDEX idx_trips_status ON trips (status);

CREATE INDEX idx_payments_trip_id ON payments (trip_id);
CREATE INDEX idx_payments_rider_id ON payments (rider_id);
CREATE INDEX idx_payments_status ON payments (status);

CREATE INDEX idx_ratings_trip_id ON ratings (trip_id);
CREATE INDEX idx_ratings_rater_id ON ratings (rater_id);
CREATE INDEX idx_ratings_ratee_id ON ratings (ratee_id);

CREATE INDEX idx_notifications_user_id ON notifications (user_id);
CREATE INDEX idx_notifications_is_read ON notifications (is_read);

-- Create RPC functions

-- Function to find nearby rides
CREATE OR REPLACE FUNCTION find_nearby_rides(
    origin_point GEOGRAPHY(POINT, 4326),
    dest_point GEOGRAPHY(POINT, 4326),
    max_radius_m INTEGER DEFAULT 5000,
    departure_window_hours INTEGER DEFAULT 2
)
RETURNS TABLE (
    ride_id UUID,
    driver_name VARCHAR(100),
    driver_rating DECIMAL(3,2),
    vehicle_info TEXT,
    price_per_seat DECIMAL(10,2),
    available_seats INTEGER,
    distance_m INTEGER,
    approx_eta_min INTEGER,
    departure_time TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        r.id as ride_id,
        p.full_name as driver_name,
        p.rating as driver_rating,
        CONCAT(v.make, ' ', v.model, ' (', v.year, ')') as vehicle_info,
        r.price_per_seat,
        r.available_seats,
        ST_Distance(r.origin_location, origin_point)::INTEGER as distance_m,
        EXTRACT(EPOCH FROM (r.departure_time - NOW()))::INTEGER / 60 as approx_eta_min,
        r.departure_time
    FROM rides r
    JOIN profiles p ON r.driver_id = p.id
    JOIN vehicles v ON r.vehicle_id = v.id
    WHERE r.status = 'active'
        AND r.available_seats > 0
        AND r.departure_time > NOW()
        AND r.departure_time <= NOW() + INTERVAL '1 hour' * departure_window_hours
        AND ST_DWithin(r.origin_location, origin_point, max_radius_m)
        AND ST_DWithin(r.destination_location, dest_point, max_radius_m)
    ORDER BY 
        ST_Distance(r.origin_location, origin_point),
        r.departure_time;
END;
$$ LANGUAGE plpgsql;

-- Function to calculate distance between two points
CREATE OR REPLACE FUNCTION calculate_distance(
    point1 GEOGRAPHY(POINT, 4326),
    point2 GEOGRAPHY(POINT, 4326)
)
RETURNS DECIMAL AS $$
BEGIN
    RETURN ST_Distance(point1, point2);
END;
$$ LANGUAGE plpgsql;

-- Row Level Security (RLS) policies
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE rides ENABLE ROW LEVEL SECURITY;
ALTER TABLE ride_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view their own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Vehicles policies
CREATE POLICY "Users can view their own vehicles" ON vehicles
    FOR SELECT USING (auth.uid() = driver_id);

CREATE POLICY "Users can insert their own vehicles" ON vehicles
    FOR INSERT WITH CHECK (auth.uid() = driver_id);

CREATE POLICY "Users can update their own vehicles" ON vehicles
    FOR UPDATE USING (auth.uid() = driver_id);

-- Rides policies
CREATE POLICY "Users can view active rides" ON rides
    FOR SELECT USING (status = 'active');

CREATE POLICY "Drivers can manage their own rides" ON rides
    FOR ALL USING (auth.uid() = driver_id);

-- Ride requests policies
CREATE POLICY "Users can view their own ride requests" ON ride_requests
    FOR SELECT USING (auth.uid() = rider_id);

CREATE POLICY "Users can create ride requests" ON ride_requests
    FOR INSERT WITH CHECK (auth.uid() = rider_id);

CREATE POLICY "Users can update their own ride requests" ON ride_requests
    FOR UPDATE USING (auth.uid() = rider_id);

-- Matches policies
CREATE POLICY "Users can view their own matches" ON matches
    FOR SELECT USING (auth.uid() = rider_id OR auth.uid() = driver_id);

CREATE POLICY "Users can update their own matches" ON matches
    FOR UPDATE USING (auth.uid() = rider_id OR auth.uid() = driver_id);

-- Trips policies
CREATE POLICY "Users can view their own trips" ON trips
    FOR SELECT USING (auth.uid() = rider_id OR auth.uid() = driver_id);

CREATE POLICY "Users can update their own trips" ON trips
    FOR UPDATE USING (auth.uid() = rider_id OR auth.uid() = driver_id);

-- Payments policies
CREATE POLICY "Users can view their own payments" ON payments
    FOR SELECT USING (auth.uid() = rider_id OR auth.uid() = driver_id);

CREATE POLICY "Users can create payments" ON payments
    FOR INSERT WITH CHECK (auth.uid() = rider_id);

-- Ratings policies
CREATE POLICY "Users can view ratings for their trips" ON ratings
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM trips t 
            WHERE t.id = ratings.trip_id 
            AND (t.rider_id = auth.uid() OR t.driver_id = auth.uid())
        )
    );

CREATE POLICY "Users can create ratings for their trips" ON ratings
    FOR INSERT WITH CHECK (
        auth.uid() = rater_id AND
        EXISTS (
            SELECT 1 FROM trips t 
            WHERE t.id = ratings.trip_id 
            AND (t.rider_id = auth.uid() OR t.driver_id = auth.uid())
        )
    );

-- Notifications policies
CREATE POLICY "Users can view their own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

-- Create triggers for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_vehicles_updated_at BEFORE UPDATE ON vehicles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_rides_updated_at BEFORE UPDATE ON rides
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ride_requests_updated_at BEFORE UPDATE ON ride_requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_matches_updated_at BEFORE UPDATE ON matches
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_trips_updated_at BEFORE UPDATE ON trips
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON payments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
