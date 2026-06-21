import notificationManager from '@ohos.notificationManager';
import { ReminderConfig } from '../model/Models';

export class ReminderManager {
  private static instance: ReminderManager;
  private timer: number | null = null;
  private lastNotifiedKey: string = '';

  static getInstance(): ReminderManager {
    if (!ReminderManager.instance) {
      ReminderManager.instance = new ReminderManager();
    }
    return ReminderManager.instance;
  }

  applyConfig(config: ReminderConfig): void {
    if (this.timer !== null) {
      clearInterval(this.timer);
      this.timer = null;
    }
    if (!config.enabled) {
      return;
    }
    this.lastNotifiedKey = 'growth_last_notify_' + config.intervalDays;
    const self = this;
    const check = () => {
      self.checkAndNotify(config);
    };
    this.timer = setInterval(check, 60 * 1000) as unknown as number;
    setTimeout(check, 2000);
  }

  private checkAndNotify(config: ReminderConfig): void {
    const now = new Date();
    if (now.getHours() !== config.hour || now.getMinutes() !== config.minute) {
      return;
    }
    const todayStr = now.toISOString().slice(0, 10);
    const last = AppStorage.get<string>(this.lastNotifiedKey) || '';
    if (last === todayStr) {
      return;
    }
    AppStorage.setOrCreate(this.lastNotifiedKey, todayStr);
    this.sendNotification('测量孩子身高体重', '到时间啦，记得记录今天的身高和体重哦~');
  }

  private async sendNotification(title: string, text: string): Promise<void> {
    try {
      const req: notificationManager.NotificationRequest = {
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: title,
            text: text
          }
        },
        deliveryTime: Date.now(),
        showDeliveryTime: true
      };
      await notificationManager.publish(req);
    } catch (e) {
      console.error('publish notification error: ' + JSON.stringify(e));
    }
  }

  testNotifyNow(): void {
    this.sendNotification('生长记录提醒', '测试通知：记得记录孩子的身高和体重~');
  }
}
