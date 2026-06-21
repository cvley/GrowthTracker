import preferences from '@ohos.data.preferences';
import { GrowthRecord, ChildProfile, ReminderConfig } from '../model/Models';

const PREFS_NAME = 'growth_tracker_prefs';
const KEY_RECORDS = 'records';
const KEY_PROFILE = 'profile';
const KEY_REMINDER = 'reminder';

export class DataManager {
  private static instance: DataManager;
  private prefs: preferences.Preferences | null = null;
  private records: GrowthRecord[] = [];
  private profile: ChildProfile | null = null;
  private reminder: ReminderConfig = new ReminderConfig(false, 9, 0, 7);
  private context: Context | null = null;
  private listeners: (() => void)[] = [];

  static getInstance(): DataManager {
    if (!DataManager.instance) {
      DataManager.instance = new DataManager();
    }
    return DataManager.instance;
  }

  init(ctx: Context): void {
    if (this.prefs) {
      return;
    }
    this.context = ctx;
    try {
      this.prefs = preferences.getPreferencesSync(ctx, { name: PREFS_NAME });
      this.loadAll();
    } catch (e) {
      console.error('DataManager init error: ' + JSON.stringify(e));
    }
  }

  private loadAll(): void {
    if (!this.prefs) {
      return;
    }
    try {
      const recordsStr = this.prefs.getSync(KEY_RECORDS, '[]') as string;
      this.records = JSON.parse(recordsStr);

      const profileStr = this.prefs.getSync(KEY_PROFILE, '') as string;
      if (profileStr) {
        this.profile = JSON.parse(profileStr);
      }

      const reminderStr = this.prefs.getSync(KEY_REMINDER, '') as string;
      if (reminderStr) {
        this.reminder = JSON.parse(reminderStr);
      }
    } catch (e) {
      console.error('DataManager loadAll error: ' + JSON.stringify(e));
    }
  }

  addRecord(heightCm: number, weightKg: number, note: string, timestamp?: number): void {
    const ts = timestamp || Date.now();
    const record = new GrowthRecord(
      'r_' + ts + '_' + Math.floor(Math.random() * 1000),
      ts,
      heightCm,
      weightKg,
      note
    );
    this.records.push(record);
    this.records.sort((a, b) => a.timestamp - b.timestamp);
    this.persistRecords();
    this.notifyListeners();
  }

  deleteRecord(id: string): void {
    this.records = this.records.filter((r) => r.id !== id);
    this.persistRecords();
    this.notifyListeners();
  }

  getRecords(): GrowthRecord[] {
    return this.records.slice();
  }

  setProfile(profile: ChildProfile): void {
    this.profile = profile;
    if (this.prefs) {
      this.prefs.putSync(KEY_PROFILE, JSON.stringify(profile));
      this.prefs.flushSync();
    }
    this.notifyListeners();
  }

  getProfile(): ChildProfile | null {
    return this.profile;
  }

  setReminder(config: ReminderConfig): void {
    this.reminder = config;
    if (this.prefs) {
      this.prefs.putSync(KEY_REMINDER, JSON.stringify(config));
      this.prefs.flushSync();
    }
    this.notifyListeners();
  }

  getReminder(): ReminderConfig {
    return this.reminder;
  }

  private persistRecords(): void {
    if (this.prefs) {
      this.prefs.putSync(KEY_RECORDS, JSON.stringify(this.records));
      this.prefs.flushSync();
    }
  }

  subscribe(listener: () => void): void {
    this.listeners.push(listener);
  }

  unsubscribe(listener: () => void): void {
    const idx = this.listeners.indexOf(listener);
    if (idx >= 0) {
      this.listeners.splice(idx, 1);
    }
  }

  private notifyListeners(): void {
    this.listeners.forEach((l) => {
      try {
        l();
      } catch (e) {
        console.error('listener error');
      }
    });
  }
}
