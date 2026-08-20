import React from 'react';
import {Pressable, StyleSheet, Text, View} from 'react-native';
import {Affirmation} from '../models/types';
import {ElevenColors, radius, spacing} from '../theme';
import {SourceBadge} from './SourceBadge';

export function AffirmationRow({
  affirmation,
  colors,
  onFavorite,
  onPress,
}: {
  affirmation: Affirmation;
  colors: ElevenColors;
  onFavorite: () => void;
  onPress?: () => void;
}): React.JSX.Element {
  return (
    <Pressable
      onPress={onPress}
      style={[styles.row, {backgroundColor: colors.surface}]}>
      <View style={styles.body}>
        <Text style={[styles.text, {color: colors.text}]}>{affirmation.text}</Text>
        <View style={styles.badgeWrap}>
          <SourceBadge isDefault={affirmation.isDefault} colors={colors} />
        </View>
      </View>
      <Pressable onPress={onFavorite} hitSlop={12} accessibilityLabel="Favorite">
        <Text style={{color: affirmation.isFavorite ? colors.accent : colors.textSecondary, fontSize: 18}}>
          {affirmation.isFavorite ? '♥' : '♡'}
        </Text>
      </Pressable>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: {
    borderRadius: 20,
    padding: spacing.md,
    marginBottom: spacing.sm,
    flexDirection: 'row',
    alignItems: 'flex-start',
  },
  body: {
    flex: 1,
    paddingRight: spacing.sm,
  },
  text: {
    fontSize: 17,
    lineHeight: 24,
    marginBottom: spacing.sm,
  },
  badgeWrap: {
    alignItems: 'flex-start',
  },
});
