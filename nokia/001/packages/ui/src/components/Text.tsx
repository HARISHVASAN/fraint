import React from 'react';
import { Text as TamaguiText, styled, TextProps as TamaguiTextProps } from '@tamagui/core';

export interface TextProps extends TamaguiTextProps {
  variant?: 'body' | 'caption' | 'heading' | 'subheading' | 'label';
  color?: 'primary' | 'secondary' | 'muted' | 'destructive' | 'success' | 'warning';
  weight?: 'normal' | 'medium' | 'semibold' | 'bold';
  children: React.ReactNode;
}

const StyledText = styled(TamaguiText, {
  name: 'Text',
  variants: {
    variant: {
      heading: {
        fontSize: '$xxl',
        fontWeight: 'bold',
        lineHeight: '$xxl',
      },
      subheading: {
        fontSize: '$xl',
        fontWeight: 'semibold',
        lineHeight: '$xl',
      },
      body: {
        fontSize: '$md',
        fontWeight: 'normal',
        lineHeight: '$md',
      },
      caption: {
        fontSize: '$sm',
        fontWeight: 'normal',
        lineHeight: '$sm',
      },
      label: {
        fontSize: '$sm',
        fontWeight: 'medium',
        lineHeight: '$sm',
      },
    },
    color: {
      primary: {
        color: '$foreground',
      },
      secondary: {
        color: '$secondaryForeground',
      },
      muted: {
        color: '$mutedForeground',
      },
      destructive: {
        color: '$destructive',
      },
      success: {
        color: '$green10',
      },
      warning: {
        color: '$orange10',
      },
    },
    weight: {
      normal: {
        fontWeight: 'normal',
      },
      medium: {
        fontWeight: '500',
      },
      semibold: {
        fontWeight: '600',
      },
      bold: {
        fontWeight: 'bold',
      },
    },
  } as const,
  defaultVariants: {
    variant: 'body',
    color: 'primary',
    weight: 'normal',
  },
});

export const Text: React.FC<TextProps> = ({
  variant = 'body',
  color = 'primary',
  weight = 'normal',
  children,
  ...props
}) => {
  return (
    <StyledText variant={variant} color={color} weight={weight} {...props}>
      {children}
    </StyledText>
  );
};

