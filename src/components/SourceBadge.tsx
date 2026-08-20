import React from 'react';
import {StyleSheet, Text, View} from 'react-native';
import {ElevenColors, radius, spacing} from '../theme';

export function SourceBadge({
  isDefault,
  colors,
}: {
  isDefault: boolean;
  colors: ElevenColors;
}): React.JSX.Element {
  return (
    <View style={[styles.badge, {backgroundColor: colors.surface}]}>
      <Text style={[styles.label, {color: colors.textSecondary}]}>
        {isDefault ? 'Default' : 'My Affirmation'}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  badge: {
    alignSelf: 'center',
    borderRadius: radius.pill,
    paddingHorizontal: spacing.sm,
    paddingVertical: 6,
  },
  label: {
    fontSize: 12,
    fontWeight: '500',
    letterSpacing: 0.4,
  },
});
