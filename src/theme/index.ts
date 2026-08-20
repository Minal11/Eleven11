import {DarkTheme, DefaultTheme, Theme} from '@react-navigation/native';

export const lightColors = {
  primary: '#C96F8A',
  primaryLight: '#F2C6D3',
  background: '#FFF7F9',
  surface: '#FCE8EE',
  accent: '#A84F6A',
  highlight: '#E99AAF',
  text: '#3D2932',
  textSecondary: '#80636E',
  softWhite: '#FFFBFC',
  cardShadow: 'rgba(61, 41, 50, 0.08)',
} as const;

export const darkColors = {
  primary: '#E99AAF',
  primaryLight: '#6A3A4A',
  background: '#1A1216',
  surface: '#2C1E24',
  accent: '#E8A0B4',
  highlight: '#C96F8A',
  text: '#FFFBFC',
  textSecondary: '#C4A8B2',
  softWhite: '#24181C',
  cardShadow: 'rgba(0, 0, 0, 0.35)',
} as const;

export type ElevenColors = {
  primary: string;
  primaryLight: string;
  background: string;
  surface: string;
  accent: string;
  highlight: string;
  text: string;
  textSecondary: string;
  softWhite: string;
  cardShadow: string;
};

export const navigationLight: Theme = {
  ...DefaultTheme,
  colors: {
    ...DefaultTheme.colors,
    primary: lightColors.primary,
    background: lightColors.background,
    card: lightColors.softWhite,
    text: lightColors.text,
    border: lightColors.primaryLight,
    notification: lightColors.accent,
  },
};

export const navigationDark: Theme = {
  ...DarkTheme,
  colors: {
    ...DarkTheme.colors,
    primary: darkColors.primary,
    background: darkColors.background,
    card: darkColors.surface,
    text: darkColors.text,
    border: darkColors.primaryLight,
    notification: darkColors.accent,
  },
};

export const spacing = {
  xs: 8,
  sm: 12,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
} as const;

export const radius = {
  card: 24,
  pill: 20,
  button: 16,
} as const;

export const brand = {
  name: 'Eleven11',
  moment: '11:11',
} as const;
