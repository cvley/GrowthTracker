import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import dataPreferences from '@ohos.data.preferences';
import notificationManager from '@ohos.notificationManager';
import { ReminderManager } from '../reminder/ReminderManager';
import { DataManager } from '../data/DataManager';

export default class EntryAbility extends UIAbility {
  onCreate(): void {
    AppStorage.setOrCreate('context', this.context);
    DataManager.getInstance().init(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error('Failed to load content, err: ' + JSON.stringify(err));
        return;
      }
    });
    try {
      notificationManager.requestEnableNotification().then(() => {
        ReminderManager.getInstance().start();
      }).catch((e) => {
        console.warn('notification permission failed: ' + JSON.stringify(e));
        ReminderManager.getInstance().start();
      });
    } catch (e) {
      console.warn('requestEnableNotification error: ' + JSON.stringify(e));
    }
  }

  onDestroy(): void {
    ReminderManager.getInstance().stop();
  }
}
