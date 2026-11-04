# BALANCE.md

## 觉醒狙击短间隔（2026-10-28后续修订）

sniperReselectDelayMs暂定**300ms**，每发之后等待再重新预瞄；下一发仍由固定线合法穿入触发，因此不是每300ms自动开枪。首发没有新增延迟，普通攻击不锁定。本轮开始时用户已自行将普攻配置改为2200，原样保留；下方1800为此前阶段记录。

## 训练模式独立参数（2026-10-28）

文件：BrawlerAutoBattleGodot/data/training.json。用户指定国王塔28000HP、220基础伤害、移速0；训练专用暂定射程1450、间隔1000ms、弹速1000、弹丸半径14，复活1500ms。塔地面半径125、显示290×330，按官方图与当前角色比例实机调整。塔伤害不乘玩家倍率，护盾/减伤正常；玩家沿用主菜单倍率。原七英雄与女枪数值未因训练修改。见TRAINING.md、D-058。

## 2026-10-28 火枪手最新适配数值

共享配置为BrawlerAutoBattleGodot/data/musketeer.json；普通/觉醒/精英形态普攻均为**1800基础伤害**，覆盖最初1600建议。6200生命、230基础移速（实际345）、67.5碰撞半径、700普攻射程、1000ms普攻间隔、1000弹速。

觉醒需3次真实普通弹命中主战角色，给3发2880狙击，弹速**18000**、最大2200射程、8额外线容差，±90°选固定方向，不控制移动和普攻。普攻轻量预测比例0.12–0.28、最多85像素、±1.2°偏差，均种子可复现并标记暂定。

精英存活5000ms解锁一次炮台：350前方距离、1000ms准备、4200生命、55半径、467射程、500ms射击、650伤害、900落地伤害/155半径。**turretLifetimeMs=0为无时限**，无生命衰减，可被摧毁，主人死亡/对局结束清理。默认1/3倍率下普通弹600、狙击960、炮台弹217、落地300。

召唤物受击不授予攻击者大招/鬼魂/觉醒命中进度；主战角色被动时间充能和正常命中充能保留。旧七英雄基础数值没有改动。42局新双人样本仅用于记录，不为预设胜率调旧角色；详见Godot/MUSKETEER.md。

## 2026-08-18 单人荒野决斗角色音量

- 单人荒野决斗角色音频使用原基准音量的50%：普通角色战斗提示实际为27.5%，普里莫流星爆炸及格斯/莫提斯胜利语音实际为40%。
- 背景音乐、胜利/失败结算音和1v1音频不变；这项调整不影响任何战斗数值或AI行为。

## 2026-08-09 可调全局伤害倍率

- 主界面范围0%–200%，步进和显示均为整数百分比；默认内部倍率保持1/3，界面四舍五入显示33%。
- 0%结算为零伤害，100%结算为基础伤害，200%结算为基础伤害两倍；最终数值继续使用`Math.round`。
- 该选项只缩放伤害。生命值、治疗、护盾初始值、移动、射程、冷却和普通攻击的基础大招充能贡献不随之改变；生命偷取仍按实际伤害计算。

## 2026-08-09 P5E Mortis

- HP 8000；基础/实际移速285/427.5；碰撞半径67.5。
- 普攻基础伤害2000、基础冷却2000 ms、触发中心距离337.5；普通冲刺202.5/180 ms，强化冲刺405/360 ms，5000 ms充满，强化期间输入伤害倍率0.65。
- 大招基础伤害1800，矩形宽202.5、长337.5，速度855，最大飞行距离1200；只对英雄本体按实际生命伤害100%吸血。
- 妙具持续5000 ms，冷却倍率0.5；追击范围650、贴身范围360、健康阈值55%、附近敌人上限2、低血目标阈值35%。
- 普通状态不自动朝敌人重定位；箱子资源导航恢复缓冲220 ms；能量块方向攻击夹角30°。

## 2026-07-31 P5D solo-showdown power economy

Only solo showdown uses the expanded 3840×2160 canvas and 3600×1860 arena. Fighters retain existing body size, collision radius, speed, cooldown, range, and base hero values.

Power configuration is centralized in `src/data/showdownPower.ts`: 15 boxes, 3000 HP, 150 px display, 65 px collision radius, 225 px box spacing, 375 px spawn clearance, 112.5 px cube display, 45 px pickup radius, +10% base owned damage/max health/current health per cube, 720 px cube detection, 960 px box detection, and 200 ms AI scans. Growth is linear and unlimited; healing and shields are unchanged.

## 2026-07-23 Result and HP-label presentation

Winner-overlay layering and pure-black HP text are visual-only changes. They do not modify health, damage, cooldowns, range, movement, charge, healing, or ability behavior.

## 2026-07-23 Shelly normal-attack cadence

Shelly normal-attack cooldown is currently 1000 ms in the character configuration. Health, movement speed, range, pellet count, damage, charge, healing, and Edgar values are unchanged. Top-HUD compaction and black fighter HP values are presentation-only.

## 2026-07-23 Presentation audio and health bars

Hero-specific normal, super, and winner voice audio is presentation-only. Moving health bars below fighters is also presentation-only; neither changes health, damage, cooldowns, charge, or movement.

## 2026-07-22 Shelly super

Shelly super pellets do not slow. Their damage, count, range, spread, projectile speed, and charge rules are unchanged.

## 2026-07-22 Opening positions

The rectangle arena's fixed opening gap is 720 px, above Shelly's 486 px normal range. Health, speed, range, cooldown, damage, and all ability rules are unchanged; only opening coordinates are fixed.

## 2026-07-22 Melee audio level

Edgar's shared melee action sound uses presentation volume `0.9`; the gun action sound uses `0.5`. These values do not affect combat balance.

## 2026-07-22 Combat floating-number colors

Floating-number colors are presentation-only: red is resolved health damage and green is actual health restored. They do not modify base damage, the global damage multiplier, lifesteal ratio, or Shelly passive healing amount.

## 2026-07-22 Attack sound effects

Gun and melee effects are presentation-only. They do not alter damage, cooldowns, charge, movement, or combat timing.

## 2026-07-22 Landing synchronization

This is a timing/position-consistency fix only. Edgar retains the existing 112 px landing gap and all combat values remain unchanged.

## 2026-07-22 Edgar landing distance

Edgar's new `landingAttackGap` is 112 px for both super and successful scarf-gadget jumps. This is deliberately below his 170 px normal-attack range and above the combined 108 px collision-radius distance. It changes landing placement only; it does not change health, move speed, damage, cooldown, charge, or lifesteal values.

## 2026-07-22 Visual-only hotfix

Transparent fighter textures and the HUD row/depth adjustment are presentation-only changes. No health, movement speed, damage, cooldown, range, charge, healing, or status-effect number changed.

## 2026-07-22 Landing follow-up rule

No numeric balance values changed. Edgar retains his configured movement speed after a super or successful scarf-gadget jump; only the post-landing direction is updated to the target's current movement direction. The rule applies no damage, healing, charge, range, cooldown, or status change.

## P2D 首轮数值调整

| 项目 | 基础值 | 实际结算值 |
|---|---:|---:|
| 全局伤害倍率 | 1 | 默认1 / 3，可由主界面调整至0–2，`Math.round` |
| 雪莉普通单发 / 五发 | 600 / 3000 | 200 / 1000 |
| 雪莉大招单发 / 九发 | 640 / 5760 | 213 / 1917 |
| 埃德加普通单段 / 两段 | 1080 / 2160 | 360 / 720 |
| 埃德加大招或妙具直接 / 范围 | 2980 / 1485 | 993 / 495 |

雪莉被动治疗保持 2340。埃德加普通攻击生命偷取按缩减后的实际伤害计算，单段 126、两段合计 252；比例仍为 35%。雪莉妙具充能为 8000 ms，埃德加妙具充能为 10000 ms。

## P2E 近战节奏

埃德加普通攻击保持 170 px 射程、两段间隔 100 ms、基础单段 1080（实际 360）与 35% 吸血；攻击序列冷却改为 500 ms。未改变生命值、雪莉数值或全局 1/3 伤害倍率。

雪莉普通弹最大飞行距离为 486 + 20 = 506 px；此规则只限制弹丸寿命，不改变命中伤害、射程判定或伤害倍率。

本文件保存首版暂定数值。所有数值均用于原型验证，不代表最终平衡。

## 1. 统一单位

- 距离：游戏世界像素
- 时间：毫秒
- 速度：像素/秒
- 伤害：整数生命值

## 2. P2A 英雄数据

| 原型 | 生命值 | 移速 | 伤害 | 射程 | 冷却 | 碰撞半径 | 特征 |
|---|---:|---:|---:|---:|---:|---:|---|
| 雪莉 | 7800 | 230（实际 345） | 单发 600 × 5 | 486 | 900 | 54 | 28° 扇形，900 px/s |
| 埃德加 | 7400 | 285（实际 427.5） | 单段 1080 × 2 | 170 | 750 | 54 | 两段间隔 100 ms，35% 生命偷取 |

## 3. 运动与场地

- 两个角色均按 `GLOBAL_MOVE_SPEED_MULTIPLIER = 1.5` 后的移速持续直线运动。
- 初始位置与方向由随机种子生成；不使用 `Math.random()`。
- 矩形边界与角色圆形碰撞均为弹性反弹，不造成伤害。
- P1 不包含障碍物、寻路、追踪、超级技能或主动位置决策。

## 4. P2A 被动与充能

- 雪莉生命首次降至 40% 或以下、且尚未死亡时回复 2340；每局一次。
- 大招被动充能：每秒 2.5；每 100 点 normal attack 实际伤害额外 1 点，最大 100。
- 妙具仅随时间充能：雪莉 14 秒、埃德加 18 秒，最大 100；P2A 不可释放。

## P2B 雪莉技能

- 妙具：270 px、220 ms、目标距离 260–620 px，冲刺不造成伤害且撞墙提前结束。
- 大招：9 枚、每枚 640、射程 540、42° 扇形、960 px/s。
- 大招命中施加 30% 减速 1500 ms；多发只刷新持续时间。

## 4. 对局节奏目标

- 常规对局：20–45 秒。
- 极限时长：60 秒。
- 首次有效命中：开局后 3–8 秒。
- 角色碰撞和墙体反弹后仍保持各自配置移速。

## 5. 平衡原则

- 不以 50% 完全平衡为首轮目标，先保证行为有差异、战斗不僵死、结果可解释。
- 不通过随机暴击制造戏剧性。
- 优先调整直线运动、碰撞和攻击命中率，再调整纯数值。
- 所有数值变更必须同步记录在 `CHANGELOG.md`。
## Primo (P3A)

| Value | Base | Actual (`1/3`, rounded) |
| --- | ---: | ---: |
| HP / base speed / radius | 13000 / 230 / 54 | speed 345 |
| Normal | 4 × 760, 165 range, 80 ms, 800 ms cooldown | 4 × 253 = 1012 |
| Meteor | 3040, radius 210, 700 ms warning | 1013 |
| Jump landing / burn | 1920, radius 247 / 6 × 300 | 640 / 6 × 100 |

## P4B arena-only change

P4B established the arena at `90..990 × 250..1600` with spawns `(315,925)` and `(765,925)`. The subsequent size-synchronization decision below supersedes its former 54 px body-size assumption; P4B's HP, speed, damage, cooldown, range, and AI restrictions remain in force.

## 2026-07-25 size synchronization

All fighter collision radii are now `67.5` (54 × 1.25), so legal arena centers are `x=157.5..922.5`, `y=317.5..1532.5`. Body-bound projectile/tether dimensions and jump/effect presentation are also 1.25×. HP, speeds, damage, cooldowns, attack ranges, projectile travel distance/speed, and independent area-effect radii are unchanged.

Latest exception: Spike split-spike travel distance is now `237.5` (190 × 1.25) by explicit follow-up requirement.

## Tick (P4C)

| Value | Base | Actual (`1/3`, rounded) |
| --- | ---: | ---: |
| HP / base speed / radius | 4800 / 220 / 67.5 | speed 330 |
| Normal throw | 560 range / 2000 ms / 500 ms flight / 60% lead | three mines, 300 ms prediction |
| Mine | 1360 / 75 radius / 2200 ms | 453 damage |
| Mine triangle | 90 outer radius | 155.9 side length |
| Gadget trigger / shield | 200 / 1000 ms / 50% | incoming damage ×0.5 |
| Gadget blast / knockback | 1360 / 200 radius / 130 | 453 damage |
| Head | 2000 HP / 45 radius / Edgar base speed × 2/3 | 285 px/s |
| Head contact | 4000 / 70 visual radius | 1333 damage |

## Gus (P5C)

| Value | Base/configured | Actual |
| --- | ---: | ---: |
| HP / base speed / radius | 6600 / 220 / 67.5 | speed 330 |
| Normal balloon | 2160 / 780 range / 1150 ms | 720 damage |
| Projectile | 820 px/s / 35 radius | prediction factor 0–0.5; visual size follows radius (1v1 96 × 168, showdown 84 × 148 at radius 35) |
| Ghost pickup | 1600 heal | capped at 6600 HP |
| Ghost trigger / explosion | 42 / 200 radius / 2160 | 720 damage |
| Super shield | 5200 / 5000 ms | independent linear decay |
| Shield damage boost | ×1.25 before global multiplier | normal/ghost hit 900 |
| Enemy / projectile threat | 200 / 320 radius | 500 ms prediction |
| Super knockback | 200 range / 130 distance | zero damage |

## P5B solo-showdown balance boundary

P5B does not add per-mode hero stat multipliers. The ten-fighter mode reuses the same HP, movement speed, body radius, damage, cooldown, attack range, Super/Gadget charge, and skill configuration as 1v1.

| Showdown value | Current setting |
| --- | ---: |
| Logical canvas | 2560 × 1440 |
| Initial arena | `(80,100)–(2480,1340)` |
| Arena center | `(1280,720)` |
| Fighters | 10 |
| Shrink duration | 90,000 ms |
| Shrink damage | 0 |
| P1 victory audio | placements 1–5 |
| P1 failure audio | placements 6–10 |
