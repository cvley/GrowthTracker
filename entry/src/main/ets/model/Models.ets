export class GrowthRecord {
  id: string;
  timestamp: number;
  heightCm: number;
  weightKg: number;
  note: string;

  constructor(id: string, timestamp: number, heightCm: number, weightKg: number, note: string) {
    this.id = id;
    this.timestamp = timestamp;
    this.heightCm = heightCm;
    this.weightKg = weightKg;
    this.note = note;
  }
}

export class ChildProfile {
  name: string;
  birthday: number;
  gender: 'male' | 'female';

  constructor(name: string, birthday: number, gender: 'male' | 'female') {
    this.name = name;
    this.birthday = birthday;
    this.gender = gender;
  }
}

export class ReminderConfig {
  enabled: boolean;
  hour: number;
  minute: number;
  intervalDays: number;

  constructor(enabled: boolean, hour: number, minute: number, intervalDays: number) {
    this.enabled = enabled;
    this.hour = hour;
    this.minute = minute;
    this.intervalDays = intervalDays;
  }
}
