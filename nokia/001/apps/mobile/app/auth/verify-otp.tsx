import React, { useState, useRef, useEffect } from 'react';
import { View, ScrollView, Alert, TextInput } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Button, Input, Card, Text } from '@miles2smiles/ui';
import { useAuth } from '@/hooks/useAuth';
import { useLocalSearchParams, router } from 'expo-router';

export default function VerifyOTPScreen() {
  const [otp, setOtp] = useState(['', '', '', '', '', '']);
  const [loading, setLoading] = useState(false);
  const [resendLoading, setResendLoading] = useState(false);
  const [timer, setTimer] = useState(60);
  const { verifyOTP, resendOTP } = useAuth();
  const { phone } = useLocalSearchParams<{ phone: string }>();
  const inputRefs = useRef<TextInput[]>([]);

  useEffect(() => {
    const interval = setInterval(() => {
      setTimer((prev) => {
        if (prev <= 1) {
          clearInterval(interval);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);

    return () => clearInterval(interval);
  }, []);

  const handleOtpChange = (value: string, index: number) => {
    const newOtp = [...otp];
    newOtp[index] = value;
    setOtp(newOtp);

    // Auto-focus next input
    if (value && index < 5) {
      inputRefs.current[index + 1]?.focus();
    }
  };

  const handleKeyPress = (key: string, index: number) => {
    if (key === 'Backspace' && !otp[index] && index > 0) {
      inputRefs.current[index - 1]?.focus();
    }
  };

  const handleVerify = async () => {
    const otpString = otp.join('');
    if (otpString.length !== 6) {
      Alert.alert('Error', 'Please enter the complete OTP');
      return;
    }

    try {
      setLoading(true);
      await verifyOTP(phone, otpString);
      // Navigation will be handled by the auth hook
    } catch (error) {
      Alert.alert('Error', 'Invalid OTP. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const handleResend = async () => {
    try {
      setResendLoading(true);
      await resendOTP(phone);
      setTimer(60);
      Alert.alert('Success', 'OTP sent successfully');
    } catch (error) {
      Alert.alert('Error', 'Failed to resend OTP. Please try again.');
    } finally {
      setResendLoading(false);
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
            Verify Your Phone
          </Text>
          <Text variant="body" color="muted" style={{ textAlign: 'center' }}>
            Enter the 6-digit code sent to {phone}
          </Text>
        </View>

        <Card>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', marginBottom: 20 }}>
            {otp.map((digit, index) => (
              <Input
                key={index}
                ref={(ref) => {
                  if (ref) inputRefs.current[index] = ref;
                }}
                value={digit}
                onChangeText={(value) => handleOtpChange(value, index)}
                onKeyPress={({ nativeEvent }) => handleKeyPress(nativeEvent.key, index)}
                keyboardType="numeric"
                maxLength={1}
                textAlign="center"
                style={{
                  width: 45,
                  height: 50,
                  fontSize: 18,
                  fontWeight: 'bold',
                }}
              />
            ))}
          </View>

          <Button
            variant="primary"
            size="lg"
            loading={loading}
            onPress={handleVerify}
            style={{ marginBottom: 20 }}
          >
            Verify OTP
          </Button>

          <View style={{ alignItems: 'center' }}>
            {timer > 0 ? (
              <Text variant="caption" color="muted">
                Resend OTP in {timer}s
              </Text>
            ) : (
              <Button
                variant="ghost"
                size="sm"
                loading={resendLoading}
                onPress={handleResend}
              >
                Resend OTP
              </Button>
            )}
          </View>
        </Card>

        <View style={{ marginTop: 20, alignItems: 'center' }}>
          <Button
            variant="ghost"
            size="sm"
            onPress={() => router.back()}
          >
            Change Phone Number
          </Button>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

