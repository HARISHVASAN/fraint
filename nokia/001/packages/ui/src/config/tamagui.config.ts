import { createTamagui } from '@tamagui/core';
import { config } from '@tamagui/config/v3';
import { animations } from '@tamagui/animations-react-native';

const tamaguiConfig = createTamagui({
  ...config,
  animations,
  themes: {
    ...config.themes,
    light: {
      ...config.themes.light,
      // Custom light theme colors
      primary: '#007AFF',
      primaryForeground: '#FFFFFF',
      secondary: '#F2F2F7',
      secondaryForeground: '#1C1C1E',
      accent: '#FF9500',
      accentForeground: '#FFFFFF',
      destructive: '#FF3B30',
      destructiveForeground: '#FFFFFF',
      muted: '#F2F2F7',
      mutedForeground: '#8E8E93',
      popover: '#FFFFFF',
      popoverForeground: '#1C1C1E',
      card: '#FFFFFF',
      cardForeground: '#1C1C1E',
      border: '#E5E5EA',
      input: '#F2F2F7',
      background: '#FFFFFF',
      foreground: '#1C1C1E',
    },
    dark: {
      ...config.themes.dark,
      // Custom dark theme colors
      primary: '#0A84FF',
      primaryForeground: '#FFFFFF',
      secondary: '#1C1C1E',
      secondaryForeground: '#FFFFFF',
      accent: '#FF9F0A',
      accentForeground: '#000000',
      destructive: '#FF453A',
      destructiveForeground: '#FFFFFF',
      muted: '#1C1C1E',
      mutedForeground: '#8E8E93',
      popover: '#1C1C1E',
      popoverForeground: '#FFFFFF',
      card: '#1C1C1E',
      cardForeground: '#FFFFFF',
      border: '#38383A',
      input: '#1C1C1E',
      background: '#000000',
      foreground: '#FFFFFF',
    },
  },
  tokens: {
    ...config.tokens,
    // Custom spacing tokens
    space: {
      ...config.tokens.space,
      xs: 4,
      sm: 8,
      md: 16,
      lg: 24,
      xl: 32,
      xxl: 48,
    },
    // Custom radius tokens
    radius: {
      ...config.tokens.radius,
      xs: 4,
      sm: 8,
      md: 12,
      lg: 16,
      xl: 24,
      xxl: 32,
    },
    // Custom font size tokens
    fontSize: {
      ...config.tokens.fontSize,
      xs: 12,
      sm: 14,
      md: 16,
      lg: 18,
      xl: 20,
      xxl: 24,
      xxxl: 32,
    },
  },
});

export default tamaguiConfig;

export type Conf = typeof tamaguiConfig;

declare module '@tamagui/core' {
  interface TamaguiCustomConfig extends Conf {}
}

