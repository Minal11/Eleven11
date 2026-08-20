jest.mock('@notifee/react-native', () => ({
  __esModule: true,
  default: {
    createChannel: jest.fn(),
    requestPermission: jest.fn(),
    getNotificationSettings: jest.fn(),
    getTriggerNotificationIds: jest.fn(async () => []),
    cancelTriggerNotifications: jest.fn(),
    createTriggerNotification: jest.fn(),
    onForegroundEvent: jest.fn(),
    onBackgroundEvent: jest.fn(),
    getInitialNotification: jest.fn(),
  },
  AndroidImportance: {HIGH: 4},
  AuthorizationStatus: {AUTHORIZED: 1, PROVISIONAL: 2},
  EventType: {PRESS: 1},
  TriggerType: {TIMESTAMP: 1},
}));

jest.mock('@react-native-async-storage/async-storage', () =>
  require('@react-native-async-storage/async-storage/jest/async-storage-mock'),
);
