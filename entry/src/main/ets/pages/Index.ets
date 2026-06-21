import promptAction from '@ohos.promptAction';
import { DataManager } from '../data/DataManager';
import { ReminderManager } from '../reminder/ReminderManager';
import { GrowthRecord, ChildProfile, ReminderConfig } from '../model/Models';
import { GrowthChart } from '../components/GrowthChart';
import { GrowthReference, ageInMonths } from '../growth/GrowthReference';

@Entry
@Component
struct Index {
  @State records: GrowthRecord[] = [];
  @State profile: ChildProfile | null = null;
  @State reminder: ReminderConfig = new ReminderConfig(false, 9, 0, 7);
  @State tabIndex: number = 0;
  @State metricType: 'height' | 'weight' = 'height';

  @State inputHeight: string = '';
  @State inputWeight: string = '';
  @State inputNote: string = '';

  @State profileName: string = '';
  @State profileBirthday: string = '';
  @State profileGender: string = 'male';

  private dataMgr: DataManager = DataManager.getInstance();
  private reminderMgr: ReminderManager = ReminderManager.getInstance();

  private onDataChanged: () => void = () => {
    this.records = this.dataMgr.getRecords();
    this.profile = this.dataMgr.getProfile();
    this.reminder = this.dataMgr.getReminder();
  };

  aboutToAppear(): void {
    const ctx: Context = AppStorage.get<Context>('context') as Context;
    if (ctx) {
      this.dataMgr.init(ctx);
    }
    this.dataMgr.subscribe(this.onDataChanged);
    this.onDataChanged();
    this.reminderMgr.applyConfig(this.reminder);
    if (this.profile) {
      this.profileName = this.profile.name;
      const d = new Date(this.profile.birthday);
      this.profileBirthday = `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}-${d.getDate().toString().padStart(2, '0')}`;
      this.profileGender = this.profile.gender;
    }
  }

  aboutToDisappear(): void {
    this.dataMgr.unsubscribe(this.onDataChanged);
  }

  private parseDate(s: string): number {
    const parts = s.split('-');
    if (parts.length !== 3) {
      return Date.now();
    }
    const y = parseInt(parts[0], 10);
    const m = parseInt(parts[1], 10) - 1;
    const d = parseInt(parts[2], 10);
    return new Date(y, m, d).getTime();
  }

  private addRecord(): void {
    const h = parseFloat(this.inputHeight);
    const w = parseFloat(this.inputWeight);
    if (isNaN(h) || h <= 0 || isNaN(w) || w <= 0) {
      promptAction.showToast({ message: '请输入有效的身高和体重' });
      return;
    }
    this.dataMgr.addRecord(h, w, this.inputNote);
    this.inputHeight = '';
    this.inputWeight = '';
    this.inputNote = '';
    promptAction.showToast({ message: '记录已添加' });
  }

  private saveProfile(): void {
    if (!this.profileName || !this.profileBirthday) {
      promptAction.showToast({ message: '请填写姓名和生日' });
      return;
    }
    const birthday = this.parseDate(this.profileBirthday);
    const gender: 'male' | 'female' = this.profileGender === 'female' ? 'female' : 'male';
    this.dataMgr.setProfile(new ChildProfile(this.profileName, birthday, gender));
    promptAction.showToast({ message: '档案已保存' });
  }

  private toggleReminder(): void {
    const newCfg = new ReminderConfig(!this.reminder.enabled, this.reminder.hour,
      this.reminder.minute, this.reminder.intervalDays);
    this.dataMgr.setReminder(newCfg);
    this.reminderMgr.applyConfig(newCfg);
    promptAction.showToast({ message: newCfg.enabled ? '提醒已开启' : '提醒已关闭' });
  }

  private updateReminderHour(step: number): void {
    let h = this.reminder.hour + step;
    if (h < 0) h = 23;
    if (h > 23) h = 0;
    const newCfg = new ReminderConfig(this.reminder.enabled, h,
      this.reminder.minute, this.reminder.intervalDays);
    this.dataMgr.setReminder(newCfg);
    this.reminderMgr.applyConfig(newCfg);
  }

  private updateReminderMinute(step: number): void {
    let m = this.reminder.minute + step;
    if (m < 0) m = 59;
    if (m > 59) m = 0;
    const newCfg = new ReminderConfig(this.reminder.enabled, this.reminder.hour,
      m, this.reminder.intervalDays);
    this.dataMgr.setReminder(newCfg);
    this.reminderMgr.applyConfig(newCfg);
  }

  private updateReminderInterval(step: number): void {
    let v = this.reminder.intervalDays + step;
    if (v < 1) v = 1;
    if (v > 30) v = 30;
    const newCfg = new ReminderConfig(this.reminder.enabled, this.reminder.hour,
      this.reminder.minute, v);
    this.dataMgr.setReminder(newCfg);
    this.reminderMgr.applyConfig(newCfg);
  }

  private deleteRecord(id: string): void {
    this.dataMgr.deleteRecord(id);
  }

  private formatDate(ts: number): string {
    const d = new Date(ts);
    return `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}-${d.getDate().toString().padStart(2, '0')}`;
  }

  build() {
    Column() {
      Row() {
        Text('生长记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF');
        Blank();
        if (this.profile) {
          Text(`${this.profile.name}`)
            .fontSize(14)
            .fontColor('#FFFFFF');
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .backgroundColor('#4A90E2');

      Row() {
        this.tabButton('记录', 0);
        this.tabButton('曲线', 1);
        this.tabButton('提醒', 2);
        this.tabButton('档案', 3);
      }
      .width('100%')
      .backgroundColor('#F5F7FA');

      if (this.tabIndex === 0) {
        this.buildRecordTab();
      } else if (this.tabIndex === 1) {
        this.buildChartTab();
      } else if (this.tabIndex === 2) {
        this.buildReminderTab();
      } else {
        this.buildProfileTab();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA');
  }

  @Builder
  tabButton(label: string, idx: number) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor(this.tabIndex === idx ? '#4A90E2' : '#666666')
        .fontWeight(this.tabIndex === idx ? FontWeight.Bold : FontWeight.Normal);
      Divider()
        .color(this.tabIndex === idx ? '#4A90E2' : '#00FFFFFF')
        .strokeWidth(2)
        .margin({ top: 6 });
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      this.tabIndex = idx;
    });
  }

  @Builder
  buildRecordTab() {
    Scroll() {
      Column() {
        Column() {
          Text('添加测量记录')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 12 });

          TextInput({ placeholder: '身高 (cm)', text: this.inputHeight })
            .type(InputType.Number)
            .onChange((value: string) => {
              this.inputHeight = value;
            })
            .height(44)
            .margin({ bottom: 10 });

          TextInput({ placeholder: '体重 (kg)', text: this.inputWeight })
            .type(InputType.Number)
            .onChange((value: string) => {
              this.inputWeight = value;
            })
            .height(44)
            .margin({ bottom: 10 });

          TextInput({ placeholder: '备注 (可选)', text: this.inputNote })
            .onChange((value: string) => {
              this.inputNote = value;
            })
            .height(44)
            .margin({ bottom: 12 });

          Button('保存记录')
            .width('100%')
            .height(44)
            .backgroundColor('#4A90E2')
            .fontSize(16)
            .onClick(() => {
              this.addRecord();
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .margin({ bottom: 12 });

        Column() {
          Row() {
            Text('历史记录')
              .fontSize(16)
              .fontWeight(FontWeight.Medium);
            Blank();
            Text(`共 ${this.records.length} 条`)
              .fontSize(12)
              .fontColor('#999999');
          }
          .width('100%')
          .margin({ bottom: 10 });

          if (this.records.length === 0) {
            Text('还没有记录哦~')
              .fontSize(14)
              .fontColor('#999999')
              .width('100%')
              .height(80)
              .textAlign(TextAlign.Center);
          } else {
            List() {
              ForEach(this.records.slice().reverse(), (r: GrowthRecord) => {
                ListItem() {
                  Row() {
                    Column() {
                      Text(this.formatDate(r.timestamp))
                        .fontSize(14)
                        .fontColor('#333333');
                      if (r.note) {
                        Text(r.note)
                          .fontSize(12)
                          .fontColor('#999999')
                          .margin({ top: 2 });
                      }
                    }
                    .alignItems(HorizontalAlign.Start);

                    Blank();

                    Column() {
                      Text(`身高 ${r.heightCm.toFixed(1)} cm`)
                        .fontSize(13)
                        .fontColor('#333333');
                      Text(`体重 ${r.weightKg.toFixed(2)} kg`)
                        .fontSize(13)
                        .fontColor('#333333')
                        .margin({ top: 2 });
                      if (this.profile) {
                        const months = ageInMonths(this.profile.birthday, r.timestamp);
                        const pH = GrowthReference.percentileFor(r.heightCm, months,
                          this.profile.gender, 'height');
                        const pW = GrowthReference.percentileFor(r.weightKg, months,
                          this.profile.gender, 'weight');
                        Text(`身高位 ${(pH * 100).toFixed(0)}% · 体重位 ${(pW * 100).toFixed(0)}%`)
                          .fontSize(11)
                          .fontColor('#666666')
                          .margin({ top: 4 });
                      }
                    }
                    .alignItems(HorizontalAlign.End);

                    Text('删除')
                      .fontSize(13)
                      .fontColor('#E74C3C')
                      .margin({ left: 12 })
                      .onClick(() => {
                        this.deleteRecord(r.id);
                      });
                  }
                  .width('100%')
                  .padding({ top: 10, bottom: 10 });
                }
                .borderRadius(8);
              }, (r: GrowthRecord) => r.id);
            }
            .width('100%');
            Divider().color('#EEEEEE');
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12);
      }
      .width('100%')
      .padding(16);
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  buildChartTab() {
    Scroll() {
      Column() {
        Row() {
          this.metricButton('身高', 'height');
          this.metricButton('体重', 'weight');
        }
        .margin({ bottom: 12 });

        GrowthChart({
          records: this.records,
          profile: this.profile,
          metric: this.metricType
        });

        Column() {
          Text('生长曲线说明')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 });
          Text('百分位参考 WHO 儿童生长标准。3%~97% 为正常范围。持续低于 3% 或高于 97% 建议咨询医生。蓝色折线上的点为实际测量值，数值表示测量值。')
            .fontSize(12)
            .fontColor('#666666')
            .lineHeight(18);
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .margin({ top: 12 });
      }
      .width('100%')
      .padding(16);
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  metricButton(label: string, value: 'height' | 'weight') {
    Text(label)
      .fontSize(14)
      .fontColor(this.metricType === value ? '#FFFFFF' : '#4A90E2')
      .padding({ left: 20, right: 20, top: 8, bottom: 8 })
      .backgroundColor(this.metricType === value ? '#4A90E2' : '#FFFFFF')
      .borderRadius(20)
      .margin({ right: 10 })
      .onClick(() => {
        this.metricType = value;
      });
  }

  @Builder
  buildReminderTab() {
    Scroll() {
      Column() {
        Column() {
          Row() {
            Text('定时提醒')
              .fontSize(16)
              .fontWeight(FontWeight.Medium);
            Blank();
            Toggle({ type: ToggleType.Switch, isOn: this.reminder.enabled })
              .onChange((isOn: boolean) => {
                this.toggleReminder();
              });
          }
          .width('100%')
          .margin({ bottom: 12 });

          Text(`当前设置: 每 ${this.reminder.intervalDays} 天 ${this.reminder.hour.toString().padStart(2, '0')}:${this.reminder.minute.toString().padStart(2, '0')} 提醒`)
            .fontSize(13)
            .fontColor('#666666')
            .width('100%')
            .margin({ bottom: 16 });

          this.reminderRow('提醒小时', this.reminder.hour, () => this.updateReminderHour(-1),
            () => this.updateReminderHour(1));
          this.reminderRow('提醒分钟', this.reminder.minute, () => this.updateReminderMinute(-1),
            () => this.updateReminderMinute(1));
          this.reminderRow('间隔天数', this.reminder.intervalDays, () => this.updateReminderInterval(-1),
            () => this.updateReminderInterval(1));

          Button('立即测试通知')
            .width('100%')
            .height(44)
            .backgroundColor('#52C41A')
            .fontSize(15)
            .margin({ top: 12 })
            .onClick(() => {
              this.reminderMgr.testNotifyNow();
              promptAction.showToast({ message: '测试通知已发送' });
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12);
      }
      .width('100%')
      .padding(16);
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  reminderRow(label: string, value: number, dec: () => void, inc: () => void) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#333333');
      Blank();
      Button('-')
        .width(36)
        .height(36)
        .backgroundColor('#E8F1FB')
        .fontColor('#4A90E2')
        .onClick(dec);
      Text(value.toString())
        .fontSize(16)
        .fontColor('#333333')
        .margin({ left: 14, right: 14 })
        .width(40)
        .textAlign(TextAlign.Center);
      Button('+')
        .width(36)
        .height(36)
        .backgroundColor('#E8F1FB')
        .fontColor('#4A90E2')
        .onClick(inc);
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 });
  }

  @Builder
  buildProfileTab() {
    Scroll() {
      Column() {
        Column() {
          Text('孩子档案')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 12 });

          Text('姓名')
            .fontSize(13)
            .fontColor('#666666')
            .width('100%');
          TextInput({ placeholder: '请输入孩子姓名', text: this.profileName })
            .onChange((value: string) => {
              this.profileName = value;
            })
            .height(44)
            .margin({ bottom: 12 });

          Text('生日 (YYYY-MM-DD)')
            .fontSize(13)
            .fontColor('#666666')
            .width('100%');
          TextInput({ placeholder: '例如 2022-06-15', text: this.profileBirthday })
            .onChange((value: string) => {
              this.profileBirthday = value;
            })
            .height(44)
            .margin({ bottom: 12 });

          Text('性别')
            .fontSize(13)
            .fontColor('#666666')
            .width('100%')
            .margin({ bottom: 8 });
          Row() {
            this.genderButton('男', 'male');
            this.genderButton('女', 'female');
          }
          .margin({ bottom: 16 });

          Button('保存档案')
            .width('100%')
            .height(44)
            .backgroundColor('#4A90E2')
            .fontSize(16)
            .onClick(() => {
              this.saveProfile();
            });

          if (this.profile) {
            const months = ageInMonths(this.profile.birthday, Date.now());
            Text(`当前年龄: ${months.toFixed(1)} 个月 (${(months / 12).toFixed(1)} 岁)`)
              .fontSize(12)
              .fontColor('#666666')
              .width('100%')
              .margin({ top: 14 })
              .textAlign(TextAlign.Center);
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12);
      }
      .width('100%')
      .padding(16);
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .layoutWeight(1);
  }

  @Builder
  genderButton(label: string, value: string) {
    Text(label)
      .fontSize(14)
      .fontColor(this.profileGender === value ? '#FFFFFF' : '#4A90E2')
      .padding({ left: 28, right: 28, top: 10, bottom: 10 })
      .backgroundColor(this.profileGender === value ? '#4A90E2' : '#FFFFFF')
      .border({ width: 1, color: '#4A90E2' })
      .borderRadius(20)
      .margin({ right: 12 })
      .onClick(() => {
        this.profileGender = value;
      });
  }
}
