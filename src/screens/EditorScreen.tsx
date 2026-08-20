import {RouteProp, useNavigation, useRoute} from '@react-navigation/native';
import React, {useMemo, useState} from 'react';
import {Pressable, StyleSheet, Text, TextInput, View} from 'react-native';
import {useEleven11} from '../hooks/useEleven11';
import {RootStackParamList} from '../navigation/types';
import {spacing} from '../theme';
import {useColors} from '../theme/useColors';

const MAX_LENGTH = 280;

export function EditorScreen(): React.JSX.Element {
  const colors = useColors();
  const navigation = useNavigation();
  const route = useRoute<RouteProp<RootStackParamList, 'Editor'>>();
  const {affirmations, addAffirmation, updateAffirmation} = useEleven11();
  const existing = useMemo(
    () => affirmations.find(item => item.id === route.params?.id),
    [affirmations, route.params?.id],
  );
  const [text, setText] = useState(existing?.text ?? '');
  const trimmed = text.trim();

  const save = () => {
    if (!trimmed) {
      return;
    }
    if (existing && !existing.isDefault) {
      updateAffirmation(existing.id, trimmed);
    } else {
      addAffirmation(trimmed);
    }
    navigation.goBack();
  };

  return (
    <View style={[styles.screen, {backgroundColor: colors.background}]}>
      <View style={styles.toolbar}>
        <Pressable onPress={() => navigation.goBack()}>
          <Text style={{color: colors.primary, fontSize: 16}}>Cancel</Text>
        </Pressable>
        <Text style={[styles.title, {color: colors.text}]}>
          {existing ? 'Edit Affirmation' : 'Add Affirmation'}
        </Text>
        <Pressable onPress={save} disabled={!trimmed}>
          <Text style={{color: trimmed ? colors.primary : colors.textSecondary, fontSize: 16, fontWeight: '600'}}>
            Save
          </Text>
        </Pressable>
      </View>
      <Text style={[styles.hint, {color: colors.textSecondary}]}>
        Write a short, positive affirmation.
      </Text>
      <TextInput
        value={text}
        onChangeText={value => setText(value.slice(0, MAX_LENGTH))}
        multiline
        style={[styles.input, {backgroundColor: colors.surface, color: colors.text}]}
        placeholder="I am..."
        placeholderTextColor={colors.textSecondary}
      />
      <Text style={[styles.counter, {color: colors.textSecondary}]}>
        {trimmed.length}/{MAX_LENGTH}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, paddingHorizontal: spacing.lg},
  toolbar: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingTop: spacing.md,
    marginBottom: spacing.lg,
  },
  title: {fontSize: 16, fontWeight: '600'},
  hint: {marginBottom: spacing.md, fontSize: 14},
  input: {
    minHeight: 180,
    borderRadius: 24,
    padding: spacing.md,
    fontSize: 20,
    textAlignVertical: 'top',
  },
  counter: {marginTop: spacing.sm, fontSize: 12},
});
