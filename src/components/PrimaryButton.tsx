import React from 'react';
import {Pressable, StyleSheet, Text} from 'react-native';
import {ElevenColors, radius, spacing} from '../theme';

export function PrimaryButton({
  label,
  onPress,
  colors,
  muted = false,
}: {
  label: string;
  onPress: () => void;
  colors: ElevenColors;
  muted?: boolean;
}): React.JSX.Element {
  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.button,
        {backgroundColor: muted ? colors.surface : colors.primary},
      ]}>
      <Text style={[styles.label, {color: muted ? colors.primary : colors.softWhite}]}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    borderRadius: radius.pill,
    paddingHorizontal: 22,
    paddingVertical: 12,
  },
  label: {
    fontSize: 15,
    fontWeight: '600',
  },
});
