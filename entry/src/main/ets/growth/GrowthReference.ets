export interface ZScorePoint {
  ageMonths: number;
  m: number;
  sd: number;
}

export class GrowthReference {
  private static maleHeight: ZScorePoint[] = [
    { ageMonths: 0, m: 49.9, sd: 1.9 },
    { ageMonths: 1, m: 54.7, sd: 2.0 },
    { ageMonths: 2, m: 58.4, sd: 2.1 },
    { ageMonths: 3, m: 61.4, sd: 2.2 },
    { ageMonths: 6, m: 67.6, sd: 2.3 },
    { ageMonths: 9, m: 72.0, sd: 2.5 },
    { ageMonths: 12, m: 75.7, sd: 2.7 },
    { ageMonths: 18, m: 82.3, sd: 2.9 },
    { ageMonths: 24, m: 87.8, sd: 3.1 },
    { ageMonths: 36, m: 96.1, sd: 3.6 },
    { ageMonths: 48, m: 103.3, sd: 4.1 },
    { ageMonths: 60, m: 110.0, sd: 4.6 },
    { ageMonths: 72, m: 116.0, sd: 5.1 },
    { ageMonths: 84, m: 121.7, sd: 5.6 },
    { ageMonths: 96, m: 127.4, sd: 6.2 },
    { ageMonths: 108, m: 133.4, sd: 6.8 },
    { ageMonths: 120, m: 139.6, sd: 7.3 }
  ];

  private static femaleHeight: ZScorePoint[] = [
    { ageMonths: 0, m: 49.1, sd: 1.9 },
    { ageMonths: 1, m: 53.7, sd: 2.0 },
    { ageMonths: 2, m: 57.1, sd: 2.1 },
    { ageMonths: 3, m: 59.8, sd: 2.2 },
    { ageMonths: 6, m: 65.7, sd: 2.3 },
    { ageMonths: 9, m: 70.1, sd: 2.5 },
    { ageMonths: 12, m: 74.0, sd: 2.7 },
    { ageMonths: 18, m: 80.7, sd: 2.9 },
    { ageMonths: 24, m: 86.4, sd: 3.2 },
    { ageMonths: 36, m: 95.1, sd: 3.7 },
    { ageMonths: 48, m: 102.7, sd: 4.3 },
    { ageMonths: 60, m: 109.4, sd: 4.8 },
    { ageMonths: 72, m: 115.5, sd: 5.4 },
    { ageMonths: 84, m: 121.3, sd: 5.9 },
    { ageMonths: 96, m: 127.3, sd: 6.5 },
    { ageMonths: 108, m: 133.9, sd: 7.1 },
    { ageMonths: 120, m: 140.7, sd: 7.5 }
  ];

  private static maleWeight: ZScorePoint[] = [
    { ageMonths: 0, m: 3.3, sd: 0.4 },
    { ageMonths: 1, m: 4.5, sd: 0.5 },
    { ageMonths: 2, m: 5.6, sd: 0.6 },
    { ageMonths: 3, m: 6.4, sd: 0.7 },
    { ageMonths: 6, m: 7.9, sd: 0.9 },
    { ageMonths: 9, m: 8.9, sd: 1.0 },
    { ageMonths: 12, m: 9.6, sd: 1.1 },
    { ageMonths: 18, m: 10.9, sd: 1.2 },
    { ageMonths: 24, m: 12.2, sd: 1.3 },
    { ageMonths: 36, m: 14.3, sd: 1.6 },
    { ageMonths: 48, m: 16.3, sd: 1.8 },
    { ageMonths: 60, m: 18.3, sd: 2.1 },
    { ageMonths: 72, m: 20.5, sd: 2.5 },
    { ageMonths: 84, m: 22.9, sd: 2.9 },
    { ageMonths: 96, m: 25.6, sd: 3.4 },
    { ageMonths: 108, m: 28.8, sd: 3.9 },
    { ageMonths: 120, m: 32.3, sd: 4.5 }
  ];

  private static femaleWeight: ZScorePoint[] = [
    { ageMonths: 0, m: 3.2, sd: 0.4 },
    { ageMonths: 1, m: 4.2, sd: 0.5 },
    { ageMonths: 2, m: 5.1, sd: 0.6 },
    { ageMonths: 3, m: 5.8, sd: 0.7 },
    { ageMonths: 6, m: 7.3, sd: 0.9 },
    { ageMonths: 9, m: 8.2, sd: 1.0 },
    { ageMonths: 12, m: 8.9, sd: 1.1 },
    { ageMonths: 18, m: 10.2, sd: 1.2 },
    { ageMonths: 24, m: 11.5, sd: 1.3 },
    { ageMonths: 36, m: 13.9, sd: 1.6 },
    { ageMonths: 48, m: 16.0, sd: 1.9 },
    { ageMonths: 60, m: 18.2, sd: 2.2 },
    { ageMonths: 72, m: 20.6, sd: 2.6 },
    { ageMonths: 84, m: 23.3, sd: 3.1 },
    { ageMonths: 96, m: 26.5, sd: 3.7 },
    { ageMonths: 108, m: 30.3, sd: 4.3 },
    { ageMonths: 120, m: 34.5, sd: 4.9 }
  ];

  static getTable(gender: 'male' | 'female', metric: 'height' | 'weight'): ZScorePoint[] {
    if (metric === 'height') {
      return gender === 'male' ? this.maleHeight : this.femaleHeight;
    }
    return gender === 'male' ? this.maleWeight : this.femaleWeight;
  }

  static interpolate(ageMonths: number, gender: 'male' | 'female', metric: 'height' | 'weight'): {
    m: number;
    sd: number;
  } {
    const table = this.getTable(gender, metric);
    if (ageMonths <= table[0].ageMonths) {
      return { m: table[0].m, sd: table[0].sd };
    }
    const last = table[table.length - 1];
    if (ageMonths >= last.ageMonths) {
      return { m: last.m, sd: last.sd };
    }
    for (let i = 0; i < table.length - 1; i++) {
      if (ageMonths >= table[i].ageMonths && ageMonths <= table[i + 1].ageMonths) {
        const a = table[i];
        const b = table[i + 1];
        const t = (ageMonths - a.ageMonths) / (b.ageMonths - a.ageMonths);
        return {
          m: a.m + (b.m - a.m) * t,
          sd: a.sd + (b.sd - a.sd) * t
        };
      }
    }
    return { m: last.m, sd: last.sd };
  }

  static computeZScore(value: number, ageMonths: number, gender: 'male' | 'female',
    metric: 'height' | 'weight'): number {
    const ref = this.interpolate(ageMonths, gender, metric);
    if (ref.sd <= 0) {
      return 0;
    }
    return (value - ref.m) / ref.sd;
  }

  static zScoreToPercentile(z: number): number {
    return 0.5 * (1 + this.erf(z / Math.SQRT2));
  }

  private static erf(x: number): number {
    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;
    const sign = x < 0 ? -1 : 1;
    const ax = Math.abs(x);
    const t = 1.0 / (1.0 + p * ax);
    const y = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * Math.exp(-ax * ax);
    return sign * y;
  }

  static percentileFor(value: number, ageMonths: number, gender: 'male' | 'female',
    metric: 'height' | 'weight'): number {
    const z = this.computeZScore(value, ageMonths, gender, metric);
    return this.zScoreToPercentile(z);
  }
}

export function ageInMonths(birthday: number, at: number): number {
  const ms = at - birthday;
  return ms / (1000 * 60 * 60 * 24 * 30.4375);
}
