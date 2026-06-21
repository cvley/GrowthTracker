import { GrowthRecord, ChildProfile } from '../model/Models';
import { GrowthReference, ageInMonths } from '../growth/GrowthReference';

interface ChartDataItem {
  x: number;
  y: number;
  label: string;
  value: number;
  rawTime: number;
}

@Component
export struct GrowthChart {
  @Prop records: GrowthRecord[] = [];
  @Prop profile: ChildProfile | null = null;
  @Prop metric: 'height' | 'weight' = 'height';

  @State chartWidth: number = 600;
  @State chartHeight: number = 260;
  private paddingLeft: number = 48;
  private paddingRight: number = 16;
  private paddingTop: number = 16;
  private paddingBottom: number = 40;

  private formatDate(ts: number): string {
    const d = new Date(ts);
    const m = (d.getMonth() + 1).toString();
    const day = d.getDate().toString();
    return `${m}/${day}`;
  }

  private buildItems(): ChartDataItem[] {
    const innerWidth = this.chartWidth - this.paddingLeft - this.paddingRight;
    const records = this.records;
    if (records.length === 0) {
      return [];
    }
    const n = records.length;
    const itemWidth = n > 1 ? innerWidth / (n - 1) : innerWidth;
    return records.map((r, idx) => {
      const x = this.paddingLeft + itemWidth * idx;
      const value = this.metric === 'height' ? r.heightCm : r.weightKg;
      return {
        x: x,
        y: 0,
        label: this.formatDate(r.timestamp),
        value: value,
        rawTime: r.timestamp
      };
    });
  }

  private computeYRange(items: ChartDataItem[]): { yMin: number; yMax: number } {
    if (items.length === 0) {
      return this.metric === 'height' ? { yMin: 50, yMax: 120 } : { yMin: 3, yMax: 30 };
    }
    let values = items.map((it) => it.value);
    let yMin = Math.min(...values);
    let yMax = Math.max(...values);
    if (this.profile) {
      const latest = items[items.length - 1].rawTime;
      const months = ageInMonths(this.profile.birthday, latest);
      const ref = GrowthReference.interpolate(months, this.profile.gender, this.metric);
      yMin = Math.min(yMin, ref.m - ref.sd * 2);
      yMax = Math.max(yMax, ref.m + ref.sd * 2);
    }
    const pad = (yMax - yMin) * 0.15;
    yMin = Math.max(0, yMin - pad);
    yMax = yMax + pad;
    return { yMin: yMin, yMax: yMax };
  }

  private yToPixel(value: number, yMin: number, yMax: number): number {
    const innerH = this.chartHeight - this.paddingTop - this.paddingBottom;
    const ratio = (value - yMin) / (yMax - yMin || 1);
    return this.paddingTop + innerH * (1 - ratio);
  }

  build() {
    Column() {
      Row() {
        Text(this.metric === 'height' ? '身高趋势 (cm)' : '体重趋势 (kg)')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333');
        Blank();
        if (this.records.length > 0 && this.profile) {
          const latest = this.records[this.records.length - 1];
          const months = ageInMonths(this.profile.birthday, latest.timestamp);
          const value = this.metric === 'height' ? latest.heightCm : latest.weightKg;
          const pctl = GrowthReference.percentileFor(value, months, this.profile.gender, this.metric);
          Text(`最新百分位: ${(pctl * 100).toFixed(1)}%`)
            .fontSize(12)
            .fontColor('#666666');
        }
      }
      .width('100%')
      .margin({ bottom: 8 });

      if (this.records.length === 0) {
        Text('暂无数据，添加第一条记录吧~')
          .fontSize(14)
          .fontColor('#999999')
          .width('100%')
          .height(this.chartHeight)
          .textAlign(TextAlign.Center);
      } else {
        this.buildChart();
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12);
  }

  @Builder
  private buildChart() {
    const items = this.buildItems();
    const range = this.computeYRange(items);
    const yMin = range.yMin;
    const yMax = range.yMax;
    const innerH = this.chartHeight - this.paddingTop - this.paddingBottom;
    const yStep = (yMax - yMin) / 4;
    const yLabels: number[] = [];
    for (let i = 0; i <= 4; i++) {
      yLabels.push(yMin + yStep * i);
    }

    Stack() {
      Column() {
        Canvas()
          .onReady((ctx2d: CanvasRenderingContext2D) => {
            ctx2d.clearRect(0, 0, this.chartWidth, this.chartHeight);
            ctx2d.save();
            ctx2d.strokeStyle = '#EEEEEE';
            ctx2d.lineWidth = 1;
            for (let i = 0; i <= 4; i++) {
              const y = this.yToPixel(yLabels[i], yMin, yMax);
              ctx2d.beginPath();
              ctx2d.moveTo(this.paddingLeft, y);
              ctx2d.lineTo(this.chartWidth - this.paddingRight, y);
              ctx2d.stroke();
            }
            if (items.length >= 2) {
              ctx2d.strokeStyle = '#4A90E2';
              ctx2d.lineWidth = 2;
              ctx2d.beginPath();
              items.forEach((it, idx) => {
                const y = this.yToPixel(it.value, yMin, yMax);
                if (idx === 0) {
                  ctx2d.moveTo(it.x, y);
                } else {
                  ctx2d.lineTo(it.x, y);
                }
              });
              ctx2d.stroke();
            }
            ctx2d.fillStyle = '#4A90E2';
            items.forEach((it) => {
              const y = this.yToPixel(it.value, yMin, yMax);
              ctx2d.beginPath();
              ctx2d.arc(it.x, y, 3, 0, Math.PI * 2);
              ctx2d.fill();
            });
            ctx2d.restore();
          })
          .width(this.chartWidth)
          .height(this.chartHeight - this.paddingBottom + 8);

        Row() {
          ForEach(items, (item: ChartDataItem) => {
            Text(item.label)
              .fontSize(10)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)
              .width(this.itemWidthHelper(items.length))
              .layoutWeight(0);
          });
        }
        .padding({ left: this.paddingLeft, right: this.paddingRight })
        .width(this.chartWidth);
      }
      .width(this.chartWidth);

      Column() {
        ForEach(yLabels.slice().reverse(), (v: number) => {
          Text(v.toFixed(1))
            .fontSize(10)
            .fontColor('#999999')
            .width(this.paddingLeft - 4)
            .textAlign(TextAlign.End)
            .layoutWeight(1);
        });
      }
      .width(this.chartWidth)
      .height(this.chartHeight - this.paddingBottom + 8)
      .padding({ top: this.paddingTop, bottom: 0 })
      .position({ x: 0, y: 0 });

      ForEach(items, (item: ChartDataItem) => {
        Text(item.value.toFixed(1))
          .fontSize(10)
          .fontColor('#4A90E2')
          .position({
            x: item.x - 16,
            y: this.yToPixel(item.value, yMin, yMax) - 16
          });
      });
    }
    .width(this.chartWidth)
    .height(this.chartHeight + 24);
  }

  private itemWidthHelper(n: number): number {
    const innerWidth = this.chartWidth - this.paddingLeft - this.paddingRight;
    if (n <= 1) {
      return innerWidth;
    }
    return innerWidth / (n - 1);
  }
}
