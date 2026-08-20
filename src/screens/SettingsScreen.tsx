import React from 'react';
import {Platform, ScrollView, StyleSheet, Text, View} from 'react-native';
import {SafeAreaView} from 'react-native-safe-area-context';
import {useEleven11} from '../hooks/useEleven11';
import {AffirmationSource, sourceLabels} from '../models/types';
import {brand, spacing} from '../theme';
import {useColors} from '../theme/useColors';

export function SettingsScreen(): React.JSX.Element {
  const colors = useColors();
  const {settings, updateSettings} = useEleven11();

  return (
    <SafeAreaView style={{flex: 1, backgroundColor: colors.background}}>
    <ScrollView style={{flex: 1, backgroundColor: colors.background}} contentContainerStyle={styles.content}>
      <Text style={[styles.title, {color: colors.text}]}>Settings</Text>

      <Text style={[styles.section, {color: colors.textSecondary}]}>AFFIRMATION SOURCE</Text>
      <View style={[styles.segmented, {backgroundColor: colors.surface}]}>
        {(Object.keys(sourceLabels) as AffirmationSource[]).map(key => {
          const active = settings.affirmationSource === key;
          return (
            <Text
              key={key}
              onPress={() => updateSettings({affirmationSource: key})}
              style={[
                styles.segment,
                {
                  backgroundColor: active ? colors.primary : 'transparent',
                  color: active ? colors.softWhite : colors.textSecondary,
                },
              ]}>
              {sourceLabels[key].title}
            </Text>
          );
        })}
      </View>
      <Text style={[styles.body, {color: colors.textSecondary}]}>
        {sourceLabels[settings.affirmationSource].detail} Today, widgets, and 11:11 notifications all use this same pool.
      </Text>

      <Text style={[styles.section, {color: colors.textSecondary}]}>ADD THE ELEVEN11 WIDGET</Text>
      <View style={[styles.card, {backgroundColor: colors.surface}]}>
        <Text style={[styles.body, {color: colors.text}]}>
          Eleven11 cannot place a widget on your Home Screen automatically. Your phone keeps that control with you.
        </Text>
        {Platform.OS === 'ios' ? (
          <>
            <Text style={[styles.step, {color: colors.text}]}>
              1. Touch and hold an empty area on the Home Screen, then tap Edit and Add Widget.
            </Text>
            <Text style={[styles.step, {color: colors.text}]}>2. Search for Eleven11.</Text>
            <Text style={[styles.step, {color: colors.text}]}>
              3. Choose a Small or Medium Home Screen widget, or a Lock Screen widget, then tap Add Widget.
            </Text>
          </>
        ) : (
          <>
            <Text style={[styles.step, {color: colors.text}]}>
              1. Touch and hold an empty area on the Home Screen.
            </Text>
            <Text style={[styles.step, {color: colors.text}]}>2. Tap Widgets, then search for Eleven11.</Text>
            <Text style={[styles.step, {color: colors.text}]}>3. Add the widget to your Home Screen.</Text>
          </>
        )}
        <Text style={[styles.body, {color: colors.text, marginTop: spacing.sm}]}>
          The widget shows one affirmation and aims for about one new line each hour. iOS and Android decide the actual refresh timing.
        </Text>
      </View>

      <Text style={[styles.section, {color: colors.textSecondary}]}>ELEVEN11</Text>
      <View style={[styles.card, {backgroundColor: colors.surface}]}>
        <Text style={[styles.body, {color: colors.text}]}>
          11:11 feature: {settings.eleven11Enabled ? 'On' : 'Off'}
        </Text>
        <Text style={[styles.body, {color: colors.text}]}>
          Appearance follows your phone’s Light or Dark Mode.
        </Text>
      </View>

      <Text style={[styles.section, {color: colors.textSecondary}]}>ABOUT</Text>
      <View style={[styles.card, {backgroundColor: colors.surface}]}>
        <Text style={[styles.body, {color: colors.text}]}>App: {brand.name}</Text>
        <Text style={[styles.body, {color: colors.text}]}>
          A calm, offline companion for daily affirmations on iPhone and Android. Phase 1 keeps everything on this device.
        </Text>
      </View>
    </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  content: {padding: spacing.lg, paddingBottom: spacing.xxl},
  title: {fontSize: 32, fontWeight: '300', marginBottom: spacing.lg},
  section: {marginTop: spacing.lg, marginBottom: spacing.sm, fontSize: 12, letterSpacing: 1},
  body: {fontSize: 15, lineHeight: 22},
  step: {fontSize: 15, lineHeight: 22, marginTop: spacing.sm},
  card: {borderRadius: 20, padding: spacing.md},
  segmented: {flexDirection: 'row', borderRadius: 18, padding: 4},
  segment: {
    flex: 1,
    textAlign: 'center',
    paddingVertical: 8,
    borderRadius: 14,
    overflow: 'hidden',
    fontSize: 13,
    fontWeight: '600',
  },
});
