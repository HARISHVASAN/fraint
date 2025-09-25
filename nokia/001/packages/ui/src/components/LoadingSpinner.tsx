import React from 'react';
import { ActivityIndicator, View } from 'react-native';
import { styled } from '@tamagui/core';

export interface LoadingSpinnerProps {
  size?: 'small' | 'large';
  color?: string;
  overlay?: boolean;
  message?: string;
}

const Container = styled(View, {
  justifyContent: 'center',
  alignItems: 'center',
  variants: {
    overlay: {
      true: {
        position: 'absolute',
        top: 0,
        left: 0,
        right: 0,
        bottom: 0,
        backgroundColor: 'rgba(255, 255, 255, 0.8)',
        zIndex: 1000,
      },
    },
  },
});

const Message = styled(View, {
  marginTop: '$sm',
});

export const LoadingSpinner: React.FC<LoadingSpinnerProps> = ({
  size = 'large',
  color = '#007AFF',
  overlay = false,
  message,
}) => {
  return (
    <Container overlay={overlay}>
      <ActivityIndicator size={size} color={color} />
      {message && <Message>{message}</Message>}
    </Container>
  );
};

