import React from 'react';
import {Linking, Platform, ScrollView, StyleSheet, Switch, Text, View} from 'react-native';
import {SafeAreaView} from 'react-native-safe-area-context';
import {useEleven11} from '../hooks/useEleven11';
import {
  AffirmationSource,
  MAX_ELEVEN11_COUNT,
  MIN_ELEVEN11_COUNT,
  NotificationMode,
  modeLabels,
  sourceLabels,
} from '../models/types';
import {spacing} from '../theme';
import {useColors} from '../theme/useColors';

export function Eleven11Screen(): React.JSX.Element {
  const colors = useColors();
  const {settings, updateSettings, enableEleven11} = useEleven11();

  return (
    <SafeAreaView style={{flex: 1, backgroundColor: colors.background}}>
    <ScrollView style={{flex: 1, backgroundColor: colors.background}} contentContainerStyle={styles.content}>
      <Text style={[styles.title, {color: colors.text}]}>Eleven11</Text>
      <Row label="Enable Eleven11" colors={colors}>
        <Switch
          value={settings.eleven11Enabled}
          onValueChange={value => {
            enableEleven11(value).catch(() => undefined);
          }}
          trackColor={{true: colors.primary, false: colors.primaryLight}}
        />
      </Row>
      <Text style={[styles.footer, {color: colors.textSecondary}]}>
        Receive a special affirmation moment at 11:11.
      </Text>

      <Text style={[styles.section, {color: colors.textSecondary}]}>TIME</Text>
      <Row label="11:11 AM" colors={colors}>
        <Switch
          value={settings.eleven11AMEnabled}
          onValueChange={value => updateSettings({eleven11AMEnabled: value})}
          trackColor={{true: colors.primary, false: colors.primaryLight}}
        />
      </Row>
      <Row label="11:11 PM" colors={colors}>
        <Switch
          value={settings.eleven11PMEnabled}
          onValueChange={value => updateSettings({eleven11PMEnabled: value})}
          trackColor={{true: colors.primary, false: colors.primaryLight}}
        />
      </Row>

      <Text style={[styles.section, {color: colors.textSecondary}]}>NUMBER OF AFFIRMATIONS</Text>
      <Row label={`${settings.eleven11Count} affirmations`} colors={colors}>
        <View style={styles.stepper}>
          <Text
            style={[styles.step, {color: colors.primary}]}
            onPress={() =>
              updateSettings({eleven11Count: Math.max(MIN_ELEVEN11_COUNT, settings.eleven11Count - 1)})
            }>
            −
          </Text>
          <Text
            style={[styles.step, {color: colors.primary}]}
            onPress={() =>
              updateSettings({eleven11Count: Math.min(MAX_ELEVEN11_COUNT, settings.eleven11Count + 1)})
            }>
            +
          </Text>
        </View>
      </Row>

      <Text style={[styles.section, {color: colors.textSecondary}]}>AFFIRMATION SOURCE</Text>
      <Segmented
        values={(Object.keys(sourceLabels) as AffirmationSource[]).map(key => ({
          key,
          label: sourceLabels[key].title,
        }))}
        selected={settings.affirmationSource}
        onChange={value => updateSettings({affirmationSource: value as AffirmationSource})}
        colors={colors}
      />
      <Text style={[styles.footer, {color: colors.textSecondary}]}>
        This is the same pool used by Today, widgets, and 11:11 notifications.
      </Text>

      <Text style={[styles.section, {color: colors.textSecondary}]}>NOTIFICATION STYLE</Text>
      <Segmented
        values={(Object.keys(modeLabels) as NotificationMode[]).map(key => ({
          key,
          label: modeLabels[key].title,
        }))}
        selected={settings.notificationMode}
        onChange={value => updateSettings({notificationMode: value as NotificationMode})}
        colors={colors}
      />
      <Text style={[styles.footer, {color: colors.textSecondary}]}>
        {modeLabels[settings.notificationMode].detail}
      </Text>

      <Text style={[styles.section, {color: colors.textSecondary}]}>SOUND</Text>
      <Row label={settings.soundEnabled ? 'Sound On' : 'Sound Off'} colors={colors}>
        <Switch
          value={settings.soundEnabled}
          onValueChange={value => updateSettings({soundEnabled: value})}
          trackColor={{true: colors.primary, false: colors.primaryLight}}
        />
      </Row>

      {Platform.OS === 'android' ? (
        <Text
          style={[styles.link, {color: colors.primary}]}
          onPress={() => Linking.openSettings()}>
          Open system notification settings
        </Text>
      ) : null}
    </ScrollView>
    </SafeAreaView>
  );
}

function Row({
  label,
  children,
  colors,
}: {
  label: string;
  children: React.ReactNode;
  colors: ReturnType<typeof useColors>;
}): React.JSX.Element {
  return (
    <View style={[styles.row, {backgroundColor: colors.surface}]}>
      <Text style={[styles.rowLabel, {color: colors.text}]}>{label}</Text>
      {children}
    </View>
  );
}

function Segmented({
  values,
  selected,
  onChange,
  colors,
}: {
  values: Array<{key: string; label: string}>;
  selected: string;
  onChange: (value: string) => void;
  colors: ReturnType<typeof useColors>;
}): React.JSX.Element {
  return (
    <View style={[styles.segmented, {backgroundColor: colors.surface}]}>
      {values.map(value => {
        const active = value.key === selected;
        return (
          <Text
            key={value.key}
            onPress={() => onChange(value.key)}
            style={[
              styles.segment,
              {
                backgroundColor: active ? colors.primary : 'transparent',
                color: active ? colors.softWhite : colors.textSecondary,
              },
            ]}>
            {value.label}
          </Text>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  content: {padding: spacing.lg, paddingBottom: spacing.xxl},
  title: {fontSize: 32, fontWeight: '300', marginBottom: spacing.lg},
  section: {marginTop: spacing.lg, marginBottom: spacing.sm, fontSize: 12, letterSpacing: 1},
  footer: {marginTop: spacing.xs, fontSize: 13, lineHeight: 18},
  row: {
    borderRadius: 18,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: spacing.xs,
  },
  rowLabel: {fontSize: 16, flex: 1, paddingRight: spacing.sm},
  stepper: {flexDirection: 'row', gap: spacing.md},
  step: {fontSize: 28, width: 28, textAlign: 'center'},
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
  link: {marginTop: spacing.lg, fontSize: 15},
});
