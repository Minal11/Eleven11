import {useNavigation} from '@react-navigation/native';
import {NativeStackNavigationProp} from '@react-navigation/native-stack';
import React, {useRef} from 'react';
import {StyleSheet, Text, View} from 'react-native';
import {SafeAreaView} from 'react-native-safe-area-context';
import {PrimaryButton} from '../components/PrimaryButton';
import {SourceBadge} from '../components/SourceBadge';
import {useEleven11} from '../hooks/useEleven11';
import {RootStackParamList} from '../navigation/types';
import {brand, spacing} from '../theme';
import {useColors} from '../theme/useColors';

export function TodayScreen(): React.JSX.Element {
  const colors = useColors();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const {current, next, previous, toggleFavorite, showingMineFallback} = useEleven11();
  const startX = useRef(0);

  return (
    <SafeAreaView
      style={[styles.screen, {backgroundColor: colors.background}]}
      onStartShouldSetResponder={() => true}
      onResponderGrant={event => {
        startX.current = event.nativeEvent.pageX;
      }}
      onResponderRelease={event => {
        const delta = event.nativeEvent.pageX - startX.current;
        if (delta < -40) {
          next();
        } else if (delta > 40) {
          previous();
        }
      }}>
      <Text style={[styles.moment, {color: colors.textSecondary}]}>{brand.moment}</Text>
      {current ? (
        <>
          <View style={styles.center}>
            <Text style={[styles.affirmation, {color: colors.text}]}>{current.text}</Text>
            <SourceBadge isDefault={current.isDefault} colors={colors} />
            {showingMineFallback ? (
              <Text style={[styles.fallback, {color: colors.textSecondary}]}>
                Your collection is empty, so a default affirmation is shown.
              </Text>
            ) : null}
          </View>
          <View style={styles.actions}>
            <PrimaryButton
              label={current.isFavorite ? 'Favorited' : 'Favorite'}
              muted
              colors={colors}
              onPress={() => toggleFavorite(current.id)}
            />
            <PrimaryButton label="Next" colors={colors} onPress={next} />
          </View>
        </>
      ) : (
        <View style={styles.empty}>
          <Text style={[styles.affirmation, {color: colors.text}]}>
            Add an affirmation to begin.
          </Text>
          <PrimaryButton
            label="Add Affirmation"
            colors={colors}
            onPress={() => navigation.navigate('Editor', {})}
          />
        </View>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {
    flex: 1,
    alignItems: 'center',
    paddingHorizontal: spacing.xl,
    paddingTop: spacing.lg,
  },
  moment: {
    fontSize: 12,
    fontWeight: '600',
    letterSpacing: 8,
  },
  center: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  affirmation: {
    fontSize: 32,
    fontWeight: '300',
    lineHeight: 42,
    textAlign: 'center',
    marginBottom: spacing.lg,
  },
  fallback: {
    textAlign: 'center',
    fontSize: 13,
    marginTop: spacing.sm,
  },
  actions: {
    marginBottom: spacing.xl,
    flexDirection: 'row',
    gap: spacing.md,
  },
  empty: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.lg,
  },
});
