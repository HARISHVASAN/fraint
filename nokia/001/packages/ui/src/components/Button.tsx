import React from 'react';
import { Button as TamaguiButton, styled, ButtonProps as TamaguiButtonProps } from '@tamagui/core';
import { ActivityIndicator } from 'react-native';

export interface ButtonProps extends TamaguiButtonProps {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'destructive';
  size?: 'sm' | 'md' | 'lg';
  loading?: boolean;
  disabled?: boolean;
  children: React.ReactNode;
}

const StyledButton = styled(TamaguiButton, {
  name: 'Button',
  borderRadius: '$md',
  fontWeight: '600',
  cursor: 'pointer',
  pressStyle: {
    opacity: 0.8,
    scale: 0.98,
  },
  variants: {
    variant: {
      primary: {
        backgroundColor: '$primary',
        color: '$primaryForeground',
        borderWidth: 0,
        hoverStyle: {
          backgroundColor: '$primary',
          opacity: 0.9,
        },
      },
      secondary: {
        backgroundColor: '$secondary',
        color: '$secondaryForeground',
        borderWidth: 0,
        hoverStyle: {
          backgroundColor: '$secondary',
          opacity: 0.9,
        },
      },
      outline: {
        backgroundColor: 'transparent',
        color: '$primary',
        borderWidth: 1,
        borderColor: '$primary',
        hoverStyle: {
          backgroundColor: '$primary',
          color: '$primaryForeground',
        },
      },
      ghost: {
        backgroundColor: 'transparent',
        color: '$primary',
        borderWidth: 0,
        hoverStyle: {
          backgroundColor: '$muted',
        },
      },
      destructive: {
        backgroundColor: '$destructive',
        color: '$destructiveForeground',
        borderWidth: 0,
        hoverStyle: {
          backgroundColor: '$destructive',
          opacity: 0.9,
        },
      },
    },
    size: {
      sm: {
        paddingHorizontal: '$sm',
        paddingVertical: '$xs',
        fontSize: '$sm',
        height: 32,
      },
      md: {
        paddingHorizontal: '$md',
        paddingVertical: '$sm',
        fontSize: '$md',
        height: 40,
      },
      lg: {
        paddingHorizontal: '$lg',
        paddingVertical: '$md',
        fontSize: '$lg',
        height: 48,
      },
    },
    disabled: {
      true: {
        opacity: 0.5,
        cursor: 'not-allowed',
        pressStyle: {
          opacity: 0.5,
          scale: 1,
        },
      },
    },
  } as const,
  defaultVariants: {
    variant: 'primary',
    size: 'md',
  },
});

export const Button: React.FC<ButtonProps> = ({
  variant = 'primary',
  size = 'md',
  loading = false,
  disabled = false,
  children,
  ...props
}) => {
  return (
    <StyledButton
      variant={variant}
      size={size}
      disabled={disabled || loading}
      {...props}
    >
      {loading ? (
        <ActivityIndicator
          size="small"
          color={variant === 'primary' || variant === 'destructive' ? 'white' : '#007AFF'}
        />
      ) : (
        children
      )}
    </StyledButton>
  );
};

