import React from 'react';
import {Pressable, StyleSheet, Text} from 'react-native';
import {ElevenColors, radius, spacing} from '../theme';

export function FilterChip({
  title,
  selected,
  colors,
  onPress,
}: {
  title: string;
  selected: boolean;
  colors: ElevenColors;
  onPress: () => void;
}): React.JSX.Element {
  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.chip,
        {backgroundColor: selected ? colors.primary : colors.surface},
      ]}
      accessibilityRole="button"
      accessibilityState={{selected}}>
      <Text style={[styles.label, {color: selected ? colors.softWhite : colors.textSecondary}]}>
        {title}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  chip: {
    borderRadius: radius.pill,
    paddingHorizontal: 14,
    paddingVertical: spacing.xs,
    marginRight: spacing.xs,
  },
  label: {
    fontSize: 13,
    fontWeight: '500',
  },
});
