# 生长记录 HarmonyOS 工程

## 功能概览
- **定时提醒**：按指定间隔（天）在指定时间弹出系统通知，提醒测量孩子身高与体重。
- **记录录入**：输入身高、体重和备注，自动保存到本地。
- **生长曲线**：使用 Canvas 绘制身高/体重折线图，同时基于 WHO 生长参考计算每条记录的百分位。
- **孩子档案**：录入姓名、生日、性别，作为百分位计算的基础。

## 目录结构
```
GrowthTracker/
├─ AppScope/
│  └─ app.json5
├─ entry/
│  └─ src/main/
│     ├─ ets/
│     │  ├─ entryability/EntryAbility.ets       # 应用入口
│     │  ├─ pages/Index.ets                     # 主页面（4个Tab）
│     │  ├─ components/GrowthChart.ets          # 生长曲线折线图组件
│     │  ├─ model/Models.ets                    # 数据模型
│     │  ├─ data/DataManager.ets                # 本地持久化 (preferences)
│     │  ├─ reminder/ReminderManager.ets        # 定时提醒 (notification)
│     │  └─ growth/GrowthReference.ets          # WHO 参考数据 & Z/百分位计算
│     ├─ resources/base/                        # 资源（字符串/颜色/图标）
│     └─ module.json5                           # 模块清单
├─ build-profile.json5
└─ oh-package.json5
```

## 使用说明
1. 使用 DevEco Studio 打开 `GrowthTracker` 目录。
2. 将 `AppScope/resources/base/media` 下放置名为 `app_icon.png` 的应用图标，
   将 `entry/src/main/resources/base/media` 下放置名为 `icon.png` 的模块图标。
3. 连接 HarmonyOS 设备或启动模拟器后点击运行。
4. 首次使用先到「档案」Tab 填写孩子信息，然后在「记录」Tab 录入数据，「曲线」Tab 查看趋势，「提醒」Tab 开启定时提醒。

## 核心实现要点
- **Y 轴范围**：根据实际测量值自动扩展，并结合 ±2 SD 的 WHO 参考区间，保证下小上大、标签从下到上递增。
- **点与日期对齐**：图表主体的 X 坐标与日期标签使用同一套 `itemWidth = innerWidth / (n-1)` 计算，点与日期垂直线始终对齐。
- **生长参考**：内置 0~10 岁分段的 WHO 身高/体重均值与标准差表，线性插值计算 Z-score，再通过 erf 近似转换为百分位。
- **提醒机制**：前台以分钟级轮询比对当前小时/分钟，匹配后发送系统通知；同一天避免重复发送。
