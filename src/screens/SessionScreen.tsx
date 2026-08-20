import {RouteProp, useNavigation, useRoute} from '@react-navigation/native';
import React, {useMemo} from 'react';
import {Pressable, ScrollView, StyleSheet, Text, View} from 'react-native';
import {useEleven11} from '../hooks/useEleven11';
import {RootStackParamList} from '../navigation/types';
import {selectAffirmations} from '../services/selection';
import {brand, spacing} from '../theme';
import {useColors} from '../theme/useColors';

export function SessionScreen(): React.JSX.Element {
  const colors = useColors();
  const navigation = useNavigation();
  const route = useRoute<RouteProp<RootStackParamList, 'Session'>>();
  const {sessionById, settings, affirmations} = useEleven11();

  const texts = useMemo(() => {
    const session = sessionById(route.params.sessionId);
    if (session) {
      return session.affirmationTexts;
    }
    return selectAffirmations(
      settings.eleven11Count,
      affirmations,
      settings.affirmationSource,
    ).map(item => item.text);
  }, [affirmations, route.params.sessionId, sessionById, settings]);

  const focusIndex = route.params.index;

  return (
    <View style={[styles.screen, {backgroundColor: colors.background}]}>
      <View style={styles.toolbar}>
        <View />
        <Pressable onPress={() => navigation.goBack()}>
          <Text style={{color: colors.primary, fontSize: 16, fontWeight: '500'}}>Done</Text>
        </Pressable>
      </View>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={[styles.moment, {color: colors.textSecondary}]}>{brand.moment}</Text>
        {texts.map((text, index) => (
          <Text
            key={`${index}-${text}`}
            style={[
              styles.line,
              {color: colors.text},
              focusIndex === index ? {opacity: 1} : null,
            ]}>
            {text}
          </Text>
        ))}
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1},
  toolbar: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.md,
  },
  content: {
    paddingHorizontal: spacing.xl,
    paddingBottom: spacing.xxl,
    alignItems: 'center',
  },
  moment: {
    fontSize: 12,
    fontWeight: '600',
    letterSpacing: 8,
    marginBottom: spacing.xl,
  },
  line: {
    fontSize: 28,
    fontWeight: '300',
    lineHeight: 38,
    textAlign: 'center',
    marginBottom: spacing.xxl,
  },
});
