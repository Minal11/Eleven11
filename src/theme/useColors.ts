import React from 'react';
import {useColorScheme} from 'react-native';
import {ElevenColors, darkColors, lightColors} from '../theme';

export function useColors(): ElevenColors {
  const scheme = useColorScheme();
  return scheme === 'dark' ? darkColors : lightColors;
}
