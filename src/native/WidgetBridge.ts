import {NativeModules} from 'react-native';
import {WidgetSnapshot} from '../models/types';

type WidgetBridgeNative = {
  saveSnapshot: (json: string) => Promise<boolean>;
  reloadWidgets: () => Promise<boolean>;
};

const native = NativeModules.WidgetBridge as WidgetBridgeNative | undefined;

export async function writeWidgetSnapshot(snapshot: WidgetSnapshot): Promise<void> {
  if (!native?.saveSnapshot) {
    return;
  }
  await native.saveSnapshot(JSON.stringify(snapshot));
  await native.reloadWidgets?.();
}
