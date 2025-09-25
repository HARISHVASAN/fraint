import React, { useState, useEffect } from 'react';
import { View, ScrollView, Alert } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import MapView, { Marker, PROVIDER_GOOGLE } from 'react-native-maps';
import { Button, Card, Text } from '@miles2smiles/ui';
import { useAuth } from '@/hooks/useAuth';
import { Location } from '@miles2smiles/shared';
import * as LocationService from 'react-native-geolocation-service';

export default function HomeScreen() {
  const { appUser } = useAuth();
  const [currentLocation, setCurrentLocation] = useState<Location | null>(null);
  const [pickupLocation, setPickupLocation] = useState<Location | null>(null);
  const [dropoffLocation, setDropoffLocation] = useState<Location | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    getCurrentLocation();
  }, []);

  const getCurrentLocation = async () => {
    try {
      const hasPermission = await LocationService.requestAuthorization('whenInUse');
      
      if (!hasPermission) {
        Alert.alert('Permission Required', 'Location permission is required to use this app');
        return;
      }

      LocationService.getCurrentPosition(
        (position) => {
          const location: Location = {
            latitude: position.coords.latitude,
            longitude: position.coords.longitude,
          };
          setCurrentLocation(location);
          setPickupLocation(location);
        },
        (error) => {
          console.error('Location error:', error);
          Alert.alert('Location Error', 'Unable to get your current location');
        },
        {
          enableHighAccuracy: true,
          timeout: 15000,
          maximumAge: 10000,
        }
      );
    } catch (error) {
      console.error('Location permission error:', error);
      Alert.alert('Permission Error', 'Unable to request location permission');
    }
  };

  const handleRequestRide = async () => {
    if (!pickupLocation || !dropoffLocation) {
      Alert.alert('Error', 'Please select both pickup and dropoff locations');
      return;
    }

    try {
      setLoading(true);
      // TODO: Implement ride request logic
      Alert.alert('Success', 'Ride requested successfully!');
    } catch (error) {
      Alert.alert('Error', 'Failed to request ride. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleMapPress = (event: any) => {
    const location: Location = {
      latitude: event.nativeEvent.coordinate.latitude,
      longitude: event.nativeEvent.coordinate.longitude,
    };
    
    if (!pickupLocation) {
      setPickupLocation(location);
    } else if (!dropoffLocation) {
      setDropoffLocation(location);
    } else {
      // Reset and set new pickup location
      setPickupLocation(location);
      setDropoffLocation(null);
    }
  };

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#FFFFFF' }}>
      <View style={{ flex: 1 }}>
        {/* Header */}
        <View style={{ padding: 20, backgroundColor: '#007AFF' }}>
          <Text variant="heading" color="primary" style={{ color: 'white', marginBottom: 4 }}>
            Welcome, {appUser?.firstName || 'User'}!
          </Text>
          <Text variant="body" style={{ color: 'white', opacity: 0.9 }}>
            Where would you like to go today?
          </Text>
        </View>

        {/* Map */}
        <View style={{ flex: 1 }}>
          {currentLocation && (
            <MapView
              provider={PROVIDER_GOOGLE}
              style={{ flex: 1 }}
              initialRegion={{
                latitude: currentLocation.latitude,
                longitude: currentLocation.longitude,
                latitudeDelta: 0.01,
                longitudeDelta: 0.01,
              }}
              onPress={handleMapPress}
              showsUserLocation
              showsMyLocationButton
            >
              {pickupLocation && (
                <Marker
                  coordinate={{
                    latitude: pickupLocation.latitude,
                    longitude: pickupLocation.longitude,
                  }}
                  title="Pickup Location"
                  pinColor="green"
                />
              )}
              {dropoffLocation && (
                <Marker
                  coordinate={{
                    latitude: dropoffLocation.latitude,
                    longitude: dropoffLocation.longitude,
                  }}
                  title="Dropoff Location"
                  pinColor="red"
                />
              )}
            </MapView>
          )}
        </View>

        {/* Bottom Panel */}
        <View style={{ padding: 20 }}>
          <Card>
            <View style={{ marginBottom: 16 }}>
              <Text variant="subheading" style={{ marginBottom: 8 }}>
                Trip Details
              </Text>
              
              <View style={{ marginBottom: 12 }}>
                <Text variant="label" color="muted">Pickup Location</Text>
                <Text variant="body">
                  {pickupLocation 
                    ? `${pickupLocation.latitude.toFixed(6)}, ${pickupLocation.longitude.toFixed(6)}`
                    : 'Tap on map to select'
                  }
                </Text>
              </View>

              <View style={{ marginBottom: 12 }}>
                <Text variant="label" color="muted">Dropoff Location</Text>
                <Text variant="body">
                  {dropoffLocation 
                    ? `${dropoffLocation.latitude.toFixed(6)}, ${dropoffLocation.longitude.toFixed(6)}`
                    : 'Tap on map to select'
                  }
                </Text>
              </View>

              {pickupLocation && dropoffLocation && (
                <View style={{ marginBottom: 16 }}>
                  <Text variant="label" color="muted">Estimated Fare</Text>
                  <Text variant="heading" color="primary">₹150 - ₹200</Text>
                </View>
              )}
            </View>

            <Button
              variant="primary"
              size="lg"
              loading={loading}
              onPress={handleRequestRide}
              disabled={!pickupLocation || !dropoffLocation}
            >
              {!pickupLocation ? 'Select Pickup Location' :
               !dropoffLocation ? 'Select Dropoff Location' :
               'Request Ride'}
            </Button>
          </Card>
        </View>
      </View>
    </SafeAreaView>
  );
}

