import {createBottomTabNavigator} from '@react-navigation/bottom-tabs';
import {
  NavigationContainer,
  createNavigationContainerRef,
} from '@react-navigation/native';
import {createNativeStackNavigator} from '@react-navigation/native-stack';
import React, {useEffect} from 'react';
import {useColorScheme} from 'react-native';
import {useEleven11} from '../hooks/useEleven11';
import {AffirmationsScreen} from '../screens/AffirmationsScreen';
import {EditorScreen} from '../screens/EditorScreen';
import {Eleven11Screen} from '../screens/Eleven11Screen';
import {SessionScreen} from '../screens/SessionScreen';
import {SettingsScreen} from '../screens/SettingsScreen';
import {TodayScreen} from '../screens/TodayScreen';
import {navigationDark, navigationLight} from '../theme';
import {useColors} from '../theme/useColors';
import {consumePendingSession, subscribePendingSession} from './pendingLink';
import {RootStackParamList, TabParamList} from './types';

const Stack = createNativeStackNavigator<RootStackParamList>();
const Tabs = createBottomTabNavigator<TabParamList>();
export const navigationRef = createNavigationContainerRef<RootStackParamList>();

function openSession(link: {sessionId: string; index?: number}): void {
  if (navigationRef.isReady()) {
    navigationRef.navigate('Session', link);
  }
}

function TabNavigator(): React.JSX.Element {
  const colors = useColors();
  return (
    <Tabs.Navigator
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.accent,
        tabBarInactiveTintColor: colors.textSecondary,
        tabBarStyle: {backgroundColor: colors.softWhite, borderTopColor: colors.surface},
      }}>
      <Tabs.Screen name="Today" component={TodayScreen} options={{tabBarLabel: 'Today'}} />
      <Tabs.Screen
        name="Affirmations"
        component={AffirmationsScreen}
        options={{tabBarLabel: 'Affirmations'}}
      />
      <Tabs.Screen name="Eleven11" component={Eleven11Screen} options={{tabBarLabel: 'Eleven11'}} />
      <Tabs.Screen name="Settings" component={SettingsScreen} options={{tabBarLabel: 'Settings'}} />
    </Tabs.Navigator>
  );
}

export function RootNavigator(): React.JSX.Element {
  const scheme = useColorScheme();
  const {ready} = useEleven11();

  useEffect(() => {
    if (!ready) {
      return;
    }
    const pending = consumePendingSession();
    if (pending) {
      openSession(pending);
    }
    return subscribePendingSession(openSession);
  }, [ready]);

  return (
    <NavigationContainer
      ref={navigationRef}
      theme={scheme === 'dark' ? navigationDark : navigationLight}
      linking={{
        prefixes: ['eleven11://'],
        config: {
          screens: {
            Session: 'session/:sessionId',
            Tabs: {
              screens: {
                Today: 'today',
                Affirmations: 'affirmations',
                Eleven11: 'eleven11',
                Settings: 'settings',
              },
            },
          },
        },
      }}>
      <Stack.Navigator screenOptions={{headerShown: false}}>
        <Stack.Screen name="Tabs" component={TabNavigator} />
        <Stack.Screen name="Editor" component={EditorScreen} />
        <Stack.Screen name="Session" component={SessionScreen} />
      </Stack.Navigator>
    </NavigationContainer>
  );
}
