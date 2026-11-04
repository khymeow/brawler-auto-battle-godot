# DESIGN.md

## 1v1 系列赛状态与结算边界

`BattleSession`保存选角、赛制和系列赛比分。`single`在一局结束后完成，`best_of_three`以任一方先取得2胜为完成条件；平局只增加已进行局数，不增加比分。每局仍由新的`BattleManager`和新种子独立运行，角色生命、充能和临时状态不会跨局继承。

`BattleScene`只消费系列赛只读状态并绘制比分。三局两胜的中间局不创建结算面板，也不播放最终胜利音乐和胜者语音；短暂停留后重启场景生成下一局。只有`BattleSession`确认系列赛完成后，场景才显示最终结算。

## 单人荒野决斗角色音频混音边界

`getShowdownCharacterAudioVolume`是与Phaser解耦的纯缩放函数，保留每个声音原先的基准音量并统一乘以0.5。`ShowdownBattleScene.playCharacterSound`是角色音频唯一播放入口，覆盖战斗提示、单独的流星爆炸和角色胜利语音；音乐与胜负结算声音继续使用独立的声音对象和原有音量。

## 主界面伤害设置与对局注入

`GameSettings`是在页面生命周期内持久存在的唯一用户设置状态，负责把滑杆输入取整并限制到0%–200%。`BattleSession`和`ShowdownSession`只在创建新对局时读取该状态并写入`BattleConfig.damageMultiplier`；`BattleManager`随后把它注入`CombatSystem`。场景只负责滑杆交互与显示，核心伤害结算不读取Phaser对象或DOM状态。

## P5E 莫提斯系统边界

- `BattleManager.updateMortisGadgetSteering` 只在妙具结束时间晚于当前时间时读取最近敌人坐标。普通状态不进入该分支，冲刺系统写回的前进速度会持续保留；220 ms重定位状态只约束箱子资源导航，不再延迟或开启敌人索敌。

- `MortisSystem`提供与Phaser无关的胶囊/有向矩形几何及冲刺生命周期；`BattleManager`只编排命中、伤害、吸血、AI与箱子接口；两个场景只读取视图并绘制充能条、金色减伤圈和蝙蝠群。
- `Fighter`保存每个莫提斯实例独立的连续充能、冲刺命中集合、妙具结束时间和重定位结束时间。死亡和对局清理统一清空，不存在跨实例共享状态。
- 蝙蝠群是一项不可攻击的瞬态技能视图，不创建`Fighter`或召唤物实体；逻辑碰撞始终是沿飞行方向的单个长方形。

## 普通移动不读取敌人方向

普通角色的敌人检测只返回“是否在攻击范围内”，不向移动层暴露目标坐标。`ShowdownPowerSystem`保存每个运行时角色最后一个非零单位方向，解除箱子停止状态时恢复该方向。敌人寻踪移动仅保留在已明确设计的特殊单位或技能中，例如迪克头部。

## 箱子移动让权与中立目标多段攻击

`ShowdownPowerSystem.updateSteering`按“近敌解除停止但保持原方向 > 资源移动 > 零速度恢复”顺序处理速度。箱子仍可作为移动/攻击目标，但仅在普通攻击范围内没有敌人时把角色速度设为零。`BattleManager`使用独立的 `pendingPowerBoxMeleeHits` 时间轴调度中立目标多段攻击，表现事件与伤害在同一段触发。

## 中立箱子攻击表现

箱子仍不是战斗角色，但近战攻击表现事件允许携带可选目标坐标。场景优先解析真实战斗单位；目标是箱子时使用事件坐标驱动同一套艾德加围巾或普里莫拳风系统。这样只复用攻击者表现，不为箱子引入角色回调或独立受击机制。

## 单人荒野决斗即时攻击与伤害统计

`BattleManager`先取得正常敌方目标，再判断其是否进入普通攻击范围。范围内敌人覆盖 `ShowdownPowerSystem` 提供的箱子攻击目标，但不覆盖资源移动目标。`ShowdownDamageStatsSystem`独立保存每个运行时角色的标签与累计伤害，并向场景提供已排序只读视图；`ShowdownBattleScene`只负责绘制横向柱状图。

## P5D 单人荒野决斗资源层

单人模式的箱子、能量块、资源目标锁定和拾取由 `ShowdownPowerSystem` 负责；`BattleManager` 编排统一伤害入口与角色技能，`ShowdownBattleScene` 仅渲染只读视图。AI用独立的 `movementObjective` 与 `attackTarget`，允许角色朝能量块移动时继续攻击最近敌人。箱子不是 `Fighter`，不会进入角色专属命中/死亡回调。

角色运行时保存 `baseMaxHealth`、`maxHealth` 与 `powerCubeCount`。伤害倍率通过攻击者运行时ID集中应用；重开创建新的 `BattleManager` 与 `Fighter`，天然清除上一局资源、目标和加成。

## Result-overlay layer contract and pure-black HP values

The result panel is a presentation overlay at scene depth 100, above fighters, projectiles, combat effects, and the HUD card. World-anchored HP values beneath fighters use pure black text without an outline; this keeps the displayed combat value distinct from the health-bar fill and does not affect simulation state.

## Compact top HUD and world health-value contrast

The top HUD groups both fighter names, the versus marker, charge labels, and charge bars inside one compact dark card. This reuses the space left after health bars were moved into the arena. Each fighter's world-anchored HP value is black with a light outline for contrast on the arena art. Shelly's normal-attack cadence remains configuration-owned and is set to the current 1000 ms cooldown.

## Hero-specific combat audio and fighter health bars

BattleManager emits hero-specific, presentation-only cues: Shelly normal/super, Edgar punch one/punch two, and Edgar super. BattleScene maps them to the supplied OGG files. On a non-draw result it plays the winner's corresponding lead voice alongside the existing victory presentation. Each fighter's health bar and HP number are anchored below its current world position, while names and charge bars remain in the top HUD.

## Shelly super status effects

Shelly's super remains a nine-pellet shotgun attack but does not apply slow or any other status effect. The generic StatusEffectSystem remains available for future explicitly authorized abilities and is not invoked by Shelly's current kit.

## Fixed side spawns with seeded directions

The map owns the two fixed spawn coordinates rather than BattleManager sampling spawn positions. Shelly begins at `(180, 1010)` and Edgar at `(900, 1010)`, leaving 720 px between them. BattleManager still consumes the supplied seed to select each fighter's initial movement direction, so opening movement remains varied and reproducible without allowing an immediate Shelly shot.

## Melee audio playback

BattleScene owns separate pre-created sound instances for gun and melee action cues. Edgar's existing melee cue plays at `0.9` volume, independently of the looping music and without changing attack timing, hit count, or damage.

## Combat floating-number events

CombatSystem returns the damaged target ID and any Shelly passive healing resolved by that hit. BattleManager translates resolved damage and healing into consumable presentation events. BattleScene renders damage red and healing green, so a hit that triggers Shelly's passive shows both values independently. Edgar lifesteal is based on actual normal-attack damage and only its actual restored amount is displayed.

## Shared attack sound cues

BattleManager emits one consumable audio cue when an attack action begins: `gun` for projectile-based attacks and `melee` for melee attacks. BattleScene maps those cues to shared project-local WAV assets. Multi-pellet shots and multi-hit melee sequences do not duplicate the action cue, and audio has no effect on combat damage or timing.

## Edgar jump endpoint synchronization

The target-range placement for Edgar's super and successful scarf-gadget jump updates the active `jump.landingX/Y` before `JumpSystem.update()` performs interpolation. The visual arc, the physical fighter position at `landed`, and landing damage all consume that same endpoint. A landing event must never write a second, different coordinate after the animation has reached its final frame.

## Arena audio and close landing

`BattleScene` loads the user-provided light-green arena image as the active background. It begins a looping battle track on scene creation. When a battle result first appears, it stops that loop, plays the victory track once, and explicitly stops it after 6000 ms; scene shutdown also cleans up both sounds and the delayed timer.

Edgar's post-landing placement is a combat rule in `BattleManager`, not a presentation behavior. For a super or successful scarf-gadget jump it places him 112 px from the live target, clamped inside the arena. This stays inside his 170 px normal-attack range and outside the 108 px sum-of-radii contact distance; the existing target-direction follow-up then applies.

## Transparent fighter assets and HUD layering

Fighter source art is preprocessed into project-local 32-bit ARGB files. Only the white/grey checkerboard region connected to an image edge becomes transparent; white pixels enclosed by character outlines are retained. This keeps texture presentation independent from the collision radius.

Battle HUD graphics render at depth 20 and its text at depth 21. The name, health bar, health text, charge text, and charge bars use separate rows within the area above the arena, so labels cannot be obscured by progress-bar fills.

## Asset rendering and Edgar landing direction

The approved user-supplied visual assets live in `public/assets/`. `BattleScene` owns only their loading and presentation: the grass image fills the logical arena, character images are circularly masked to their existing collision radius, and Edgar's active tether is a rotated/scaled scarf texture. Combat geometry remains radius-based and does not derive from artwork dimensions.

After Edgar lands from either his super jump or a successful scarf-gadget jump, his movement direction is replaced with the target's velocity direction sampled at that landing step. His speed stays `currentMoveSpeed`; if the target is stationary, the jump's existing exit direction is retained. This is a narrow post-landing follow-up rule, not pathfinding or homing.

## 1. 产品定位

本项目不是传统玩家操作游戏，而是“可观看、可批量配置、可录制”的 AI 自动对战内容生成器。

核心体验：

```text
选择对战组合
→ 加载封闭矩形竞技场
→ 两名角色按初始方向直线自动运动
→ 墙体、角色碰撞与攻击触发
→ 一方获胜
→ 展示结算画面
→ 可重新生成下一局
```

## 2. 首版范围

### 必须实现

- 1V1 AI 自动对战。
- 竖屏战斗场景。
- 接触攻击与远程弹道攻击。
- 两个测试原型：射手球和近战球。
- 矩形边界、圆形碰撞、伤害和死亡。
- 血量、胜负和计时 UI。
- 对局随机种子和可复现战斗。
- 可通过配置切换对战双方。

### 暂不实现

- 玩家手动操作。
- 3V3 或多人混战。
- 联机对战。
- 障碍物、草丛、地形与战争迷雾。
- 超级技能、装备、妙具、星徽或复杂成长系统。
- 完整角色库。
- 商店、账号、支付和云存档。

## 3. 画面布局

逻辑分辨率：`1080 × 1920`。

```text
┌─────────────────────────────┐
│ 左方角色状态  VS  右方角色状态 │
│ 血量 / 名称 / 超级技能充能      │
├─────────────────────────────┤
│                             │
│       俯视角战斗竞技场        │
│                             │
│  角色、直线弹道、轻量反馈占位    │
│                             │
├─────────────────────────────┤
│ 对局时间 / 随机种子 / 水印占位  │
└─────────────────────────────┘
```

UI 必须优先保证短视频中可读，不追求第一版复杂装饰。

## 4. 代码架构

建议结构：

```text
src/
├─ main.ts
├─ game/
│  ├─ GameConfig.ts
│  └─ constants.ts
├─ scenes/
│  ├─ BootScene.ts
│  ├─ BattleScene.ts
│  └─ ResultScene.ts
├─ entities/
│  ├─ Fighter.ts
│  ├─ Projectile.ts
│  └─ Obstacle.ts
├─ systems/
│  ├─ BattleManager.ts
│  ├─ CombatSystem.ts
│  ├─ ProjectileSystem.ts
│  ├─ MovementSystem.ts
│  ├─ ArenaCollisionSystem.ts
│  ├─ FighterCollisionSystem.ts
│  └─ AttackDecisionSystem.ts
│  └─ SeededRandom.ts
├─ ai/
│  ├─ AIController.ts
│  ├─ AIState.ts
│  ├─ TankAI.ts
│  ├─ ShooterAI.ts
│  └─ AssassinAI.ts
├─ ui/
│  ├─ BattleHUD.ts
│  ├─ HealthBar.ts
│  └─ ResultOverlay.ts
├─ data/
│  ├─ characters.ts
│  ├─ skills.ts
│  ├─ maps.ts
│  └─ battles.ts
└─ types/
   ├─ CharacterConfig.ts
   ├─ SkillConfig.ts
   └─ BattleConfig.ts

tests/
├─ combat.test.ts
├─ cooldown.test.ts
├─ superCharge.test.ts
├─ seededRandom.test.ts
└─ battleResult.test.ts
```

## 5. 数据模型

```ts
export interface CharacterConfig {
  id: string;
  displayName: string;
  archetype: "tank" | "shooter" | "assassin" | "controller";
  maxHealth: number;
  moveSpeed: number;
  attackDamage: number;
  attackRange: number;
  attackCooldownMs: number;
  projectileSpeed?: number;
  projectileRadius?: number;
  attackTrigger: "contact" | "proximity" | "ranged";
  collisionRadius: number;
  contactCooldownMs?: number;
}
```

```ts
export interface BattleConfig {
  leftCharacterId: string;
  rightCharacterId: string;
  mapId: string;
  seed: number;
  maxDurationMs: number;
}
```

配置必须经过运行时校验，错误配置应给出明确错误，而不是静默使用零值。

## 6. P1 自动运动与攻击

角色出生时由 SeededRandom 生成不重叠的位置与避开轴向的初始方向，之后仅做匀速直线运动。墙体反转对应速度分量；圆形角色碰撞按法线分离并交换法线速度分量。

角色不会寻找、追踪、朝向、接近、远离或闪避敌方。攻击只读取攻击类型、双方距离和冷却：接触攻击仅在一次新接触中触发；邻近攻击在射程内触发；远程攻击朝发射瞬间目标位置发射直线弹道。

## 7. 战斗确定性

同一版本、同一角色配置、同一地图和同一随机种子，应尽量产生相同结果。禁止在核心逻辑中直接散落调用 `Math.random()`。

## 8. 视频导向要求

- 开局即开始直线运动。
- 避免卡在墙内或角色持续重叠。
- 血量变化应清晰可见。
- 受击、接触攻击、子弹和碰撞应有轻量几何反馈。
- 对局超过最大时长时，按剩余生命值判定胜者；完全相同则判定平局。
- 结算画面提供重新开始按钮。

## 9. P2A 英雄与充能框架

雪莉和埃德加替代 P1 测试球。两者的基础速度保留在配置中，并且只在 Fighter 初始化时应用 `GLOBAL_MOVE_SPEED_MULTIPLIER = 1.5`；BattleManager 以 16 ms 子步进更新，防止高速角色、墙体和子弹穿透。

雪莉在 486 px 内发射 5 枚不追踪的 28° 扇形子弹。埃德加在 170 px 内发动两段普通攻击，每段独立检查距离；只有 `edgar_normal_hit` 的实际伤害可触发生命偷取。雪莉在生命首次降至 40% 或以下且未死亡时一次性回复生命。

所有伤害带有可扩展 `sourceType` 并由 CombatSystem 返回实际伤害。SuperChargeSystem 按时间和 normal attack 实际伤害充能，GadgetChargeSystem 只随时间充能。P2A 只显示满充状态，不能释放大招或妙具。

## 10. P2B 雪莉技能与状态

Fighter 使用唯一动作状态：`moving`、`normal_attacking`、`dashing`、`jumping`、`tethering`、`dead`。本轮只实现前四项中的 moving、normal_attacking、dashing、dead；jumping 和 tethering 仅保留类型。冲刺锁定期间不启动普通攻击、大招或妙具，并跳过普通角色碰撞。

雪莉大招优先于妙具：大招在 540 px 内发射 9 枚 42° 扇形、每枚 640 的超级霰弹；其伤害不充能也不触发生命偷取。妙具在 260–620 px 内沿启动瞬间记录的方向冲刺最多 270 px、持续 220 ms，撞墙提前结束且不造成伤害。

StatusEffectSystem 管理 slow：命中后速度倍率为 0.70、持续 1500 ms，多次命中不叠加而是刷新。最终速度由基础速度、全局倍率和活动状态倍率计算，因此结束时不会出现漂移。

## 12. P2D 画布与伤害结算

逻辑分辨率仍为 `1080 × 1920`。Phaser 使用 `Scale.FIT` 和 `Scale.CENTER_BOTH`，挂载到真实的 `#game-container`；HTML 根容器通过全屏 flex 负责居中，而不使用手工偏移或第二套缩放逻辑。

所有生命值伤害只由 CombatSystem 使用对局配置的0–2伤害倍率和 `Math.round` 结算一次；未提供配置时回退到 `GLOBAL_DAMAGE_MULTIPLIER = 1 / 3`。普通攻击额外携带 `baseDamageForCharge`，因此生命伤害倍率不会缩放大招命中充能；治疗、状态和移动不经过该倍率。

## 13. P2E 居中、空中状态与近战节奏

Phaser 只负责 `FIT` 等比缩放，并使用 `NO_CENTER`；CSS 的 `#game-container` 以全视口 grid 居中 Canvas。Fighter 的 `isAirborne` 仅在 JumpSystem 飞行插值期间为真，ProjectileSystem 因此跳过该目标且保留弹丸；落地恢复仍锁定移动，但不再免疫。

埃德加普通攻击是纯距离触发，不依赖新的接触事件。攻击序列在 0 ms、100 ms 结算两段，下一序列最早在前一序列开始后 500 ms 启动。

雪莉普通弹按已飞行距离销毁，最大距离为普通攻击范围加一个子弹直径；围巾在 `tethering` 阶段以几何线条渲染，跳跃开始后结束该视觉反馈。
## P3A: character selection and Primo

Boot opens CharacterSelectScene. Each side independently selects Shelly, Edgar, or Primo; BattleSession passes that explicit selection into BattleScene. A fighter instance is identified by its side-qualified ID, not its character type. Primo is a proximity tank: four punches, a fixed-position Meteor warning, and a locked-point jump whose landing can apply refresh-only burn.

## P4B portrait arena layout

The shared map configuration owns the portrait arena: `x=90..990`, `y=250..1600`, center `(540,925)`. HUD occupies `y=0..250`, combat occupies `y=250..1600`, and result controls occupy `y=1600..1920`. Collision, dash, jumps, projectiles, Meteor and Spike field placement consume those shared bounds; background and border are drawn only within them.

## 25% fighter-size rule

Fighter body size is synchronized in data and presentation: collision radius is `67.5` and the body sprite uses a `1.25×` presentation scale. Body-bound projectile radii, the tether width, jump heights, and melee effect art follow the same factor. Independent area-effect radii remain intentionally fixed so their targeting footprint does not expand merely because the combatants are larger.

## Hero asset layout

Each hero owns an isolated asset directory at `public/assets/characters/<hero-id>/`. Hero portraits, combat visuals, and hero-specific audio must load only from that directory. Arena art and truly shared music may remain in `public/assets/`; obsolete generated variants are removed rather than retained as inactive copies.

## P4C Tick

Tick is a controller with a thrown normal attack. At release, the grenade projects the target's current velocity by a configured fraction of its flight time, clamps the result to a mine-safe arena margin, and stores that fixed start/end point and duration in battle logic. It then creates three ground mines at angles 90°, 210°, and 330°. Mines own their lifetime and collision independently; presentation only reads grenade progress and mine positions.

The gadget writes a temporary incoming-damage multiplier on Tick. Expiration restores the multiplier before applying the guaranteed blast and one-shot, wall-resolved knockback.

The Super head is a separate damageable combat unit associated with its Tick owner. It continually points its velocity at the nearest living enemy fighter. Normal targeting remains unchanged unless an opposing live head is within the current fighter's normal attack range, in which case that head is preferred. Only the two main fighters determine victory.

## P5C Gus

Gus fires a straight projectile at a seeded, launch-time linear prediction point. Successful normal hits advance an instance-owned three-step state machine; only the next legal hit after full charge creates an owner-scoped ghost at the projectile contact point. Ghost pickup and Gadget detonation use runtime ownership rather than character type, so duplicate Gus fighters never share state.

The Super is threat-gated rather than readiness-gated. It checks concrete live-enemy distance first, then valid enemy damage projectiles using relative motion and closest approach. Its shield is an independent amount resolved in `CombatSystem` before health, while elapsed battle time controls linear decay. Phaser scenes consume read-only shield, ghost, charge, projectile, explosion, and sound outputs without participating in collision or damage.

## P5B mode and solo-showdown architecture

`GameMode` is explicit: `duel_1v1` and `solo_showdown`. The launcher also accepts the transient `mode_select` target. Every target owns its scene list and logical dimensions through `createGameConfig`; switching targets destroys the old Phaser game, clears its host container, and creates the new configuration.

`ShowdownSession` owns ten selection slots. Slot order fixes identity (`P1` through `P10` and `showdown-p1` through `showdown-p10`), while character IDs remain independently selectable and may repeat. `BattleManager` turns those slots into ten ordinary `Fighter` instances at a seed-shuffled permutation of ten configured spawn points.

All main fighters are hostile to all other main fighters. AI selects the nearest living enemy with a stable runtime-ID tie break; a live opposing Tick head replaces that target only while it is inside the attacker's normal range. The projectile target predicate and direct-area iteration use owner identity, so identical heroes remain enemies while a Tick owner cannot damage its own head.

`ShowdownShrinkSystem` is a pure elapsed-time function. It linearly interpolates each rectangle edge from `(80,100)–(2480,1340)` to `(1280,720)` over 90 seconds and clamps progress to 1. `BattleManager.getCurrentArena()` is the shared authority for movement, wall correction, projectiles, throws, mines, fields, heads, Meteors, and jump landings. When the legal rectangle is smaller than a body diameter, collision correction uses the center and pairwise separation stops to avoid impossible geometry and jitter.

Eliminated fighters receive `aliveCount + 1` as placement; the final survivor receives placement 1. P1 can therefore be eliminated and observed without ending the match. Presentation reads P1's locked placement only after the overall result and maps 1–5 to victory music and 6–10 to the failure cue.
