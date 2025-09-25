import React, { useState } from 'react';
import { View, ScrollView, Alert } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Button, Input, Card, Text } from '@miles2smiles/ui';
import { useAuth } from '@/hooks/useAuth';
import { isValidPhoneNumber } from '@miles2smiles/shared';

export default function LoginScreen() {
  const [phone, setPhone] = useState('');
  const [loading, setLoading] = useState(false);
  const { signInWithPhone } = useAuth();

  const handleLogin = async () => {
    if (!phone.trim()) {
      Alert.alert('Error', 'Please enter your phone number');
      return;
    }

    if (!isValidPhoneNumber(phone)) {
      Alert.alert('Error', 'Please enter a valid phone number');
      return;
    }

    try {
      setLoading(true);
      await signInWithPhone(phone);
      // Navigation will be handled by the auth hook
    } catch (error) {
      Alert.alert('Error', 'Failed to send OTP. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: '#FFFFFF' }}>
      <ScrollView
        contentContainerStyle={{
          flexGrow: 1,
          padding: 20,
          justifyContent: 'center',
        }}
      >
        <View style={{ alignItems: 'center', marginBottom: 40 }}>
          <Text variant="heading" style={{ textAlign: 'center', marginBottom: 8 }}>
            Welcome to Miles2Smiles
          </Text>
          <Text variant="body" color="muted" style={{ textAlign: 'center' }}>
            Enter your phone number to get started
          </Text>
        </View>

        <Card>
          <Input
            label="Phone Number"
            placeholder="Enter your phone number"
            value={phone}
            onChangeText={setPhone}
            keyboardType="phone-pad"
            autoComplete="tel"
            required
            helperText="We'll send you a verification code"
          />

          <Button
            variant="primary"
            size="lg"
            loading={loading}
            onPress={handleLogin}
            style={{ marginTop: 20 }}
          >
            Send OTP
          </Button>
        </Card>

        <View style={{ marginTop: 20, alignItems: 'center' }}>
          <Text variant="caption" color="muted" style={{ textAlign: 'center' }}>
            By continuing, you agree to our Terms of Service and Privacy Policy
          </Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

