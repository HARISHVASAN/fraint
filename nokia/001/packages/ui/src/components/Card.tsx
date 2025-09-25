import React from 'react';
import { Card as TamaguiCard, styled, CardProps as TamaguiCardProps } from '@tamagui/core';

export interface CardProps extends TamaguiCardProps {
  variant?: 'default' | 'elevated' | 'outlined';
  padding?: 'sm' | 'md' | 'lg';
  children: React.ReactNode;
}

const StyledCard = styled(TamaguiCard, {
  name: 'Card',
  backgroundColor: '$card',
  borderRadius: '$lg',
  borderWidth: 1,
  borderColor: '$border',
  shadowColor: '$shadowColor',
  shadowOffset: {
    width: 0,
    height: 2,
  },
  shadowOpacity: 0.1,
  shadowRadius: 3.84,
  elevation: 5,
  variants: {
    variant: {
      default: {
        backgroundColor: '$card',
        borderWidth: 1,
        borderColor: '$border',
        shadowOpacity: 0.1,
        elevation: 2,
      },
      elevated: {
        backgroundColor: '$card',
        borderWidth: 0,
        shadowOpacity: 0.25,
        elevation: 8,
        shadowRadius: 6.27,
      },
      outlined: {
        backgroundColor: 'transparent',
        borderWidth: 2,
        borderColor: '$border',
        shadowOpacity: 0,
        elevation: 0,
      },
    },
    padding: {
      sm: {
        padding: '$sm',
      },
      md: {
        padding: '$md',
      },
      lg: {
        padding: '$lg',
      },
    },
  } as const,
  defaultVariants: {
    variant: 'default',
    padding: 'md',
  },
});

export const Card: React.FC<CardProps> = ({
  variant = 'default',
  padding = 'md',
  children,
  ...props
}) => {
  return (
    <StyledCard variant={variant} padding={padding} {...props}>
      {children}
    </StyledCard>
  );
};

