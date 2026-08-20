import {useNavigation} from '@react-navigation/native';
import {NativeStackNavigationProp} from '@react-navigation/native-stack';
import React, {useMemo, useState} from 'react';
import {Alert, FlatList, Pressable, StyleSheet, Text, View} from 'react-native';
import {SafeAreaView} from 'react-native-safe-area-context';
import {AffirmationRow} from '../components/AffirmationRow';
import {FilterChip} from '../components/FilterChip';
import {useEleven11} from '../hooks/useEleven11';
import {Affirmation, AffirmationFilter} from '../models/types';
import {RootStackParamList} from '../navigation/types';
import {spacing} from '../theme';
import {useColors} from '../theme/useColors';

const FILTERS: AffirmationFilter[] = ['all', 'defaults', 'mine', 'favorites'];
const titles: Record<AffirmationFilter, string> = {
  all: 'All',
  defaults: 'Defaults',
  mine: 'Mine',
  favorites: 'Favorites',
};

export function AffirmationsScreen(): React.JSX.Element {
  const colors = useColors();
  const navigation = useNavigation<NativeStackNavigationProp<RootStackParamList>>();
  const {affirmations, toggleFavorite, deleteAffirmation} = useEleven11();
  const [filter, setFilter] = useState<AffirmationFilter>('all');

  const visible = useMemo(() => {
    switch (filter) {
      case 'defaults':
        return affirmations.filter(item => item.isDefault);
      case 'mine':
        return affirmations.filter(item => !item.isDefault);
      case 'favorites':
        return affirmations.filter(item => item.isFavorite);
      default:
        return affirmations;
    }
  }, [affirmations, filter]);

  const onLongPress = (item: Affirmation) => {
    if (item.isDefault) {
      return;
    }
    Alert.alert('Delete affirmation?', 'This cannot be undone.', [
      {text: 'Cancel', style: 'cancel'},
      {text: 'Delete', style: 'destructive', onPress: () => deleteAffirmation(item.id)},
    ]);
  };

  return (
    <SafeAreaView style={[styles.screen, {backgroundColor: colors.background}]}>
      <View style={styles.header}>
        <Text style={[styles.title, {color: colors.text}]}>Affirmations</Text>
        <Pressable
          onPress={() => navigation.navigate('Editor', {})}
          accessibilityLabel="Add Affirmation">
          <Text style={[styles.add, {color: colors.primary}]}>+</Text>
        </Pressable>
      </View>
      <View style={styles.filters}>
        {FILTERS.map(item => (
          <FilterChip
            key={item}
            title={titles[item]}
            selected={filter === item}
            colors={colors}
            onPress={() => setFilter(item)}
          />
        ))}
      </View>
      <FlatList
        data={visible}
        keyExtractor={item => item.id}
        contentContainerStyle={styles.list}
        ListEmptyComponent={
          <Text style={[styles.empty, {color: colors.textSecondary}]}>
            {emptyMessage(filter)}
          </Text>
        }
        renderItem={({item}) => (
          <Pressable onLongPress={() => onLongPress(item)}>
            <AffirmationRow
              affirmation={item}
              colors={colors}
              onFavorite={() => toggleFavorite(item.id)}
              onPress={
                item.isDefault
                  ? undefined
                  : () => navigation.navigate('Editor', {id: item.id})
              }
            />
          </Pressable>
        )}
      />
    </SafeAreaView>
  );
}

function emptyMessage(filter: AffirmationFilter): string {
  switch (filter) {
    case 'mine':
      return 'Add your own words. Default affirmations stay read-only.';
    case 'favorites':
      return 'Tap the heart on any affirmation to save it here.';
    case 'defaults':
      return 'Default affirmations will appear after Eleven11 finishes setup.';
    default:
      return 'Add an affirmation to start your collection.';
  }
}

const styles = StyleSheet.create({
  screen: {flex: 1},
  header: {
    paddingHorizontal: spacing.lg,
    paddingTop: spacing.lg,
    paddingBottom: spacing.sm,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  title: {
    fontSize: 32,
    fontWeight: '300',
  },
  add: {
    fontSize: 32,
    fontWeight: '300',
    paddingHorizontal: 8,
  },
  filters: {
    flexDirection: 'row',
    paddingHorizontal: spacing.md,
    marginBottom: spacing.md,
  },
  list: {
    paddingHorizontal: spacing.md,
    paddingBottom: spacing.xl,
  },
  empty: {
    textAlign: 'center',
    marginTop: spacing.xl,
    paddingHorizontal: spacing.lg,
  },
});
