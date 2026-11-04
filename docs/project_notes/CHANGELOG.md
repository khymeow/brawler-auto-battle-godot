> 用户复核后的新授权：用户已明确回复“可以提交github了我检查完毕”。此前“P6仅本地、不再提交”的限制适用于审阅前阶段，现允许把已复核的P6版本追加提交至同一Private仓库main。原基线保留，不强推、不发布Release；保留本地原master与其他未提交工作。

# P6 当前状态：已完成本地美术整合与回归（2026-11-04）

- Private远程基线已成功备份并新裸拉取核验： https://github.com/khymeow/brawler-auto-battle-godot ，唯一提交692503617b4a385ce40025052d17aa180ac499ff，289个文件树逐项相同、fsck通过；原本地master/HEAD与Remote保留。
- [x] 原工程/资产审计与11张修改前GPU图；[x] 官方分类实际检索；[x] 两字体与单人荒野图标下载/导入/实际使用；[x] 原生地面/中央Logo/边界、世界HUD/箱子能量反馈、三模式选择/结算统一。
- [x] 11张同seed77修改后图；[x] Godot1271+299+244逻辑；[x] 649原生UI、43专项、92女枪/36训练检查、17UI/19技能画廊；[x] PCK构建/包内启动与三模式GPU运行；[x] 219原core/skills/data/assets哈希不变。
- [x] 两场景各600真实GPU采样，P6平均4.33/4.97ms，P95为5.39/7.79ms，均无超过16.67ms帧；本机60FPS有余量，不作全设备保证。
- 本轮首次字体无头导入曾原生异常退出，经实际图形导入后后续检查通过；一次测试工具热换渲染器卡住的采样已排除并独立进程重测。官方完整地面/战斗序列未匹配，依允许方案近似/沿用；主观美术/声音与极端拥挤世界姓名仍需体验，历史跨引擎差异未扩改。
- 完整A–F验收、来源与限制：BrawlerAutoBattleGodot/docs/P6_DELIVERY.md；全部前后对照：BrawlerAutoBattleGodot/evidence/p6-compare.html；本轮文件清单：BrawlerAutoBattleGodot/P6_CHANGES.txt。
- 阶段0以后无commit/push/sync/release，美术代码资源全在本地，原未提交工作保留；没有执行旧Web/npm或新建第二套游戏。下方“等待登录”为已解除历史记录。

# CHANGELOG.md

## 2026-11-04 — P6基线准备

- 完成当前Godot审计、11张修改前GPU图、279文件清单/哈希和本地安全归档，Godot1271/299/244检查通过。
- GitHub网页仍需登录，尚未建仓/提交/推送；自动审批拒绝本机凭据列表读取，未绕过。遵守用户P6顺序，未开始本轮美术修改或新素材下载，等待网页登录后继续阶段0。

## 游戏视觉统一升级（2026-11-03开始）

- 将Godot大厅、三模式选角/路线弹窗、HUD、暂停、结算与伤害榜统一为深蓝灰/暖金竞技场风格；保留原生按钮/选项/滑杆和原功能接线。
- 最终新增内置imagegen原创大厅一PNG、两个原创SVG与来源清单。按用户后续反馈撤回过亮的新草地，三模式恢复原地图亮度和中央Logo；角色/技能/声音资产与地图几何保留。
- 增加648项真实指针/焦点/边界/状态隔离检查和16张GPU截图；原逻辑/图形与安装/185测试/Lint/构建/PCK通过。23既有core/skills/data文件哈希不变。详见ART_POLISH.md。

## 2026-10-28 — 觉醒女枪狙击短间隔

- 三发觉醒狙击之间的重新预瞄等待从16ms增至300ms，沿用既有计时逻辑；普通攻击和移动继续独立。
- 新增15项间隔回归；旧伤害断言改为读取配置，以保留用户已设普攻2200。火枪手299、训练244、原Godot1271、旧185测试和安装/Lint/构建通过，PCK已重新生成。网页大包提示保留。

## 2026-10-28 — Godot训练模式

- 新增训练入口与独立多选，复用当前九个角色路线/原技能；所有玩家与召唤物共享阵营，仅敌对中央国王塔。
- 新增训练规则组件和独立配置：塔28000HP/220基础伤害/固定位置，安全出生与跳跃落点，1500ms独立复活/新生命清理，塔毁完成与重新开始。精英5秒改按本生命计时，正常开局仍从0计。
- 实际接入三张官方Fan KitPNG：Royal Arena King、Boot Camp Arena、Blue Crown 1；塔受击/攻击/摧毁补充原创程序表现，所有已下载图都有实际用途与来源哈希。
- 新244逻辑/36实机检查/15GPU图通过；原1271/284/185回归、17+19+19图形、安装/Lint/构建与PCK训练启动通过。保留原网页大包提示、历史长时差异与缺失官方序列记录。见TRAINING.md。

## [godot-musketeer-routes] - 2026-10-28

- 新增单火枪手入口与觉醒/精英二级选角、共享普通开局和专用HUD；不虚构大招/妙具。
- 三命中觉醒/3弹循环、固定方向移动射线和相对连续进入检测、独立真实狙击；按用户修订狙击弹速18000，普攻小幅种子预判，共享基础伤害从建议1600改1800。
- 新增5秒精英、一次前方部署、独立可攻击炮台/落地伤害/射击/主人统计；按用户修订取消时间消失，死亡/重开清理。
- 召唤物（包括迪克头）受击不给攻击者任何命中充能，死亡不绘制灰色尸体/阴影，清理所属弹道残留。
- 使用用户参考图内置imagegen适配三形态小球，官方炮台与三形态静态PNG、11项公开档案OGG、可扩展实际形态胜利气泡；普通表情未确认声音和炮台摧毁专用声未强配。
- 284专项断言/43局、92图形检查/19截图、原1271断言/59局/185测试、Lint/构建、17UI/19特效与包内火枪手/炮台启动通过；旧七角色数值、54素材和旧Phaser源码不变。

## [godot-official-fankit-icons] - 2026-10-28

- 依据用户已获官方授权与仅本地使用的说明，从Fan Kit官方CDN下载8张官方超级技能/妙具PNG，保存ID、来源和哈希；未上传发布。
- 加入七英雄双人技能HUD、十人P1充能图标和短暂施放提示，保留原比例/透明通道；标记有界并随重开清理。
- 格斯普通命中不触发妙具图标，真实充能消耗才触发。战斗核心、参数、AI和旧资源未修改。
- 新增7组真实妙具GPU截图，扩展至19张；素材校验、状态/RNG隔离、Godot1271断言/59局/PCK及原185测试/Lint/构建通过。
- 扩展搜索后仍未找到可直接使用的原版战斗序列，当前接入的是官方图标；保留现有程序战斗特效，未虚称原版序列。

## [godot-combat-vfx] - 2026-10-28

- 新增独立原创特效模块：枪口、圆头弹丸与渐隐拖尾、近战弧光、命中火花/闪白、跳跃落点、陨石拖焰和爆炸、冲刺残影线、护盾流光、地雷和鬼魂提示。
- 伤害/治疗浮字分离、同角色连续数字避让与阴影；保留透明角色图，不增加常驻实色圆底。
- 特效独立RNG、有界生命周期和数量上限；重开清理。未修改战斗规则、角色参数或旧Phaser代码。
- 新增Effects图形验证入口与12张截图，验证表现不修改战斗状态/RNG；Godot1271断言、59局、PCK和原185测试/Lint/构建通过。
- 记录官方Fan Kit调查与许可边界；本轮新增官方素材0项，新效果不是原版提取资产。既有3组长时胜者差异仍待解决。

## [godot-seven-heroes-and-legacy-modes] - 2026-10-28

- 移除角色常驻实色圆底和第一阶段自定义追敌/撤离；恢复原版普通移动、资源导航、Mulberry32及16ms余量更新。
- 迁移七英雄全部技能路径、1v1/镜像/赛制/比分、十人/缩圈/资源成长/观战/名次/伤害榜、主菜单倍率及原混音边界。
- 使用54项原素材和7角色配置；新增原版参考轨迹、1271断言、59局完整对局、15张GPU图形截图与包内双模式启动验证。
- 修复PCK内目录枚举缺图，采用显式资源清单；清理旧两英雄独立变体，避免两套不同移动逻辑并存。
- 原185测试、Lint、构建通过。完整时长逐帧对照未通过：49配对46组胜者相同，3组仍不同；已如实记录，未声明完全等价。

## [godot-phase-one] - 2026-10-27

### Added

- 在仓库内新增独立Godot4.7.2/GDScript工程，迁移雪莉与埃德加完整技能、数据、AI、碰撞、伤害、充能、被动、死亡胜负和重开。
- 核心模拟与Node2D表现层分离；双跳跃共用状态机，腾空免疫弹丸、落地恢复可受击，禁止重复弹丸结算。
- 新增可切换主动接敌与legacy反弹、暂停/静音、中文HUD、旧图音资源、便携引擎启动器及PCK导出配置。
- 新增30组381断言、100局批量结果、配置与15项资产校验、5张真实渲染截图及迁移文档。

### Verified

- Godot资源导入、脚本、主场景、图形窗口、跳跃、胜负、重开、暂停、窄屏/横屏及PCK构建/启动通过。
- npm ci、旧185测试、Lint与生产构建通过。旧依赖8项审计提示和大包警告保留。
- 已明确记录新AI、8ms步进、Godot RNG和扫掠弹丸检测差异；用户听感/手感及独立EXE待后续。

## [0.1.0-arena-ui-refresh] - 2026-09-11

- Added a shared navy, cyan, coral and gold visual theme with procedural backgrounds, framed cards, aspect-preserving portraits, and hover/press button feedback.
- Rebuilt the mode picker, duel hero/format selection and ten-slot showdown picker using the existing approved artwork. Hero selection updates in place instead of restarting the scene.
- Improved slider drag capture and shutdown cleanup without changing damage settings or the combat pipeline.
- Added arena frame accents, duel timer/portraits/ready-charge colors, two-zone showdown HUD, consistent result actions and a subdued showdown result backdrop.
- Updated two existing visual-wiring assertions to the new panel construction. All 185 tests pass; clean dependency installation, ESLint and production build pass. Existing 17 dependency advisories and bundle-size warning remain.
- Initialized Git in the existing project directory; no parallel project or commit was created.


## [0.1.0-duel-match-formats] - 2026-08-26

### Added

- Added single-game and best-of-three format selection to the 1v1 character picker.
- Added Phaser-independent duel series scoring, including draw handling and reset behavior.
- Added a live best-of-three score to the top battle HUD and the final score to the completed-series result panel.

### Changed

- Best-of-three rounds now advance automatically after a 1.2-second pause until either side reaches two wins.
- Intermediate rounds do not show the result panel or play final victory music/voice; those are reserved for the completed series.

### Verification

- `npm ci` succeeded; all 22 test files / 185 tests, ESLint, TypeScript checking, and the production build passed.
- The existing 17 dependency vulnerabilities and large-chunk warning remain.

## [0.1.0-showdown-character-audio-half-volume] - 2026-08-18

### Changed

- Solo-showdown character attacks, abilities, impacts/explosions, and supported victory voices now play at 50% of their previous per-cue mix volume.
- Background music, victory/failure result audio, and all 1v1 audio remain unchanged.
- Updated stale Mortis test expectations to the existing 3000 normal damage and 3000 ms long-dash charge configuration without changing gameplay values.

### Verification

- Added focused volume-scaling and mode-isolation coverage; passed all 21 test files / 180 tests, ESLint, TypeScript checking, and the production build.
- `npm ci` passed after precisely stopping stale workspace Node/esbuild processes; no development server was started. The existing 17 dependency vulnerabilities and large-chunk warning remain.

## [0.1.0-adjustable-global-damage] - 2026-08-09

### Added

- Added a main-menu global-damage slider from 0% to 200% with a live integer percentage label.
- Added persistent page-lifetime game settings and explicit damage-multiplier propagation into duel and solo-showdown battle configs.

### Changed

- `CombatSystem` now consumes the battle-specific multiplier while retaining 1/3 as the default for compatibility and tests.
- Damage remains rounded once at the unified damage entry; healing, movement, cooldowns, ranges, and base charge contribution are unchanged.

### Verification

- Added five focused regressions and passed all 21 test files / 179 tests, ESLint, TypeScript checking, and the production build.
- Updated stale Mortis regression expectations to the current user-edited 3500 normal damage, 250/500 dash distance, and 2000 Super damage without changing those character values.

## [0.1.0-mortis-no-passive-target-steering] - 2026-08-09

### Fixed

- Fixed ordinary Mortis steering toward the nearest enemy after the 220 ms post-dash window expired.
- Restricted enemy-coordinate steering to the active five-second gadget; without the gadget, Mortis keeps the dash direction until collision, resource navigation, or another explicit special mechanic changes it.
- Strengthened the Mortis regression to cover behavior after the old reposition window as well as gadget-only pursuit.

### Verification

- `npm ci` succeeded; all 21 test files / 174 tests, ESLint, TypeScript checking, and the production build passed.
- Production build retained the existing warning that the main minified bundle exceeds 500 kB.

## [0.1.0-p5e-mortis] - 2026-08-09

### Added

- Added Mortis to duel and solo-showdown selection with 8000 HP, 427.5 actual movement speed, 202.5/405 dash distances, a 5000 ms continuous long-dash charge bar, and a five-second attack-speed gadget.
- Added continuous capsule-path dash damage with per-dash fighter/box hit sets, wall and live-shrink-boundary stopping, forward post-dash movement, and a 220 ms conservative reposition window.
- Added a 202.5×337.5 piercing bat-swarm rectangle at 855 px/s and 1200 px maximum range, 1800 base damage, per-target hit isolation, and 100% actual-health-damage lifesteal from hero bodies only.
- Added generated transparent blue bat-swarm art plus the supplied Mortis attack, Super, and victory OGG files.
- Added 15 focused Mortis regressions covering configuration, geometry, charge/reset, damage reduction, walls, multi-hit, lifesteal exclusions, gadget behavior, repositioning, and instance isolation.

### Changed

- Mortis alone uses explicit assassin pursuit steering. Existing heroes retain the previously confirmed no-auto-target movement rule.
- Showdown resource steering keeps energy cubes and power boxes above normal combat movement for Mortis; energy-cube pickup allows attacks only inside the configured 30° forward cone.

### Verification

- Clean dependency installation completed with the existing 17 dependency audit warnings.
- Browser preview was not started because Windows rejected background process creation when duplicate case-insensitive `Path/PATH` environment keys were inherited; no preview listener was left running.

## [0.1.0-mortis-ball-asset] - 2026-08-09

- Added `public/assets/characters/mortis/mortis-ball-transparent.png`, generated from the user-provided Mortis model and portrait while matching the established compact round-character style.
- Preserved Mortis's top hat, magenta band and bow tie, lavender face, yellow eyes, pointed grin, high collar/cape, and shovel in a transparent 1254 × 1254 RGBA sprite.
- No gameplay or character-selection code changed; all 159 tests, ESLint, and the production build pass.

## [0.1.0-no-enemy-movement-steering] - 2026-07-31

- Removed automatic movement steering toward nearby enemies.
- Nearby enemies now only release the box-stop state; fighters resume their last non-zero direction without using enemy coordinates.
- Added a seeded fallback only for impossible zero-history recovery and a directional anti-targeting regression; all 159 tests, ESLint, and production build pass.

## [0.1.0-showdown-ai-resume-melee-cadence] - 2026-07-31

- Made fighters resume full-speed movement in their saved prior direction when an enemy enters normal-attack range instead of remaining stopped beside a power box.
- Added seeded movement recovery when a fighter has no valid resource objective and a zero velocity.
- Replaced simultaneous box melee loops with timed pending hits: Edgar uses its original 100 ms two-hit cadence and Primo its original 80 ms four-hit cadence.
- Revalidates delayed box hits against attacker life, box life, and range; all 159 tests, ESLint, and production build pass.

## [0.1.0-tick-head-speed] - 2026-07-31

- Reduced Tick-head actual movement speed to two-thirds of its previous value, from 427.5 px/s to 285 px/s.
- Centralized the multiplier as `tickHeadMoveSpeedMultiplier` and applied it consistently to runtime speed and initial velocity.
- All 13 focused Tick tests and all 157 project tests, ESLint, and production build pass.

## [0.1.0-box-attack-visuals-tick-head-bar] - 2026-07-31

- Reused Edgar scarf and Primo punch-wind presentation events when their normal attacks target showdown power boxes, using box coordinates for animation direction.
- Preserved existing projectile presentation for ranged box attacks and added no box-specific impact effect.
- Added a live Tick-head health bar to solo showdown and switched the existing duel head bar to runtime max health.
- Added 2 regressions and expanded presentation assertions; all 157 tests, ESLint, and production build pass.

## [0.1.0-showdown-damage-chart] - 2026-07-31

- Changed showdown attack priority so an enemy inside normal-attack range is attacked before a locked power box, without replacing the movement objective.
- Added isolated per-runtime damage statistics for actual enemy health and shield damage; power-box damage is excluded.
- Added a descending ten-row horizontal damage chart above the showdown result card with stable numeric suffixes for duplicate heroes.
- Added 3 focused regressions; all 155 tests, ESLint, and production build pass.

## [0.1.0-showdown-power-indicator-scale] - 2026-07-31

- Doubled solo-showdown overhead power-cube icons from 36 px to 72 px and count text from 20 px to 40 px.
- Doubled the text stroke, adjusted horizontal spacing, and moved the group upward to preserve character-head clearance.
- Centralized the presentation values in `SHOWDOWN_POWER_CONFIG`; all 152 tests, ESLint, and production build pass.

## [0.1.0-p5d-showdown-power] - 2026-07-31

- Expanded only solo showdown to a 3840×2160 canvas, a 3600×1860 arena, scaled spawn points, and the same elapsed-time 90-second center shrink.
- Added deterministic placement of 15 neutral 3000-HP power boxes with spacing checks and a guaranteed fallback grid.
- Added single-drop box destruction, fixed one-cube fighter death drops, shrink cleanup, unique pickup resolution, and runtime-instance power counts.
- Added linear base-stat power scaling: +10% owned damage and +10% base max/current health per cube, without compounding, limits, shield growth, or healing growth.
- Split movement and attack objectives with 720 px cube detection, 960 px box detection, 200 ms scans, and stable target locks.
- Added transparent user-derived box/cube assets, world objects, damaged-box health bars, and per-fighter overhead cube counters.
- Added 20 P5D tests and updated P5B/P5C expectations to current map and user-edited Gus values; all 152 tests, ESLint, and production build pass.
- Browser verification remains blocked because safe detached Vite startup failed twice; no listener was left running.

## [0.1.0-gus-projectile-scale] - 2026-07-28

- Set Gus's normal and charged balloon collision radius to the user-confirmed 35 px.
- Replaced fixed balloon display dimensions with radius-derived scaling in both 1v1 and solo showdown.
- Preserved each mode's existing aspect ratio; radius 35 renders at 96 × 168 px in 1v1 and 84 × 148 px in showdown.
- Added regression assertions for the configured radius and both scene scaling paths.
- The two task-specific regressions, ESLint, and production build pass. The full suite is 129/132 because three pre-existing Gus assertions still expect 1600 healing and a 5200 shield while the current user-edited configuration contains 1000 and 2000; this task does not revert those balance edits.

## [0.1.0-gus-shield-label] - 2026-07-28

- Added a live parenthesized Gus shield amount immediately to the right of the world health bar in both battle modes.
- Kept the display runtime-instance scoped, integer-only, hidden for non-Gus fighters, and hidden on death.
- Added static scene-wiring regression assertions without changing combat values.

## [0.1.0-integer-combat-values] - 2026-07-28

- Standardized effective damage, healing amounts, initial health, and resulting health to nearest-integer values.
- Rounded Gus's linearly decaying shield each simulation step so absorbed damage and health overflow remain integral.
- Added one regression test; the complete suite now passes 132 tests in 18 files.

## [0.1.0-p5c-gus] - 2026-07-28

- Added Gus to portrait 1v1 and ten-fighter solo showdown with 6600 HP, concrete 220 base speed, 780 px ranged balloon attacks, 2160 base damage, and seeded per-shot prediction from 0 to 0.5.
- Added the three-hit charge / next-hit ghost state machine, collision-point ghost spawning, runtime-ID ownership, 1600 owner-only pickup healing, multiple persistent ghosts, and boundary/death/result cleanup.
- Added the owner-scoped automatic Gadget: an enemy must physically overlap an owned ghost, then all owned ghosts independently explode for 2160 base damage and are removed exactly once.
- Added the threat-gated Super: 200 px live-enemy detection or valid approaching-projectile prediction using a 320 px near radius and 500 ms closest-approach window.
- Added a 5200-point independent shield that decays linearly for 5000 ms, absorbs damage before health, boosts Gus-owned damage by 25% while nonzero, and applies a damage-free 130 px knockback inside 200 px.
- Integrated the supplied Gus body, projectile/ghost references, four audio files, a generated transparent yellow charged-projectile variant, ghost visuals, shield feedback, victory voice, and a three-cell world charge bar.
- Added 16 P5C regression tests; with the later integer-value regression, the complete suite is now 132 tests in 18 files. ESLint and production build pass; persistent-server browser verification remains intentionally skipped.

## [0.1.0-gus-ball-asset] - 2026-07-28

- Added a transparent Gus ball-character asset matching the existing rounded full-body roster style.
- Kept Gus's pale blond hair, teal shirt, brown shorts, hands, and signature blue balloon while treating the balloon as a separate accessory.
- Removed both feet, shoes, and all leg fragments; the shorts now close into a continuous round lower silhouette.
- Added no Gus gameplay configuration or scene integration in this asset-only change.
- Verified clean dependency installation, 115 automated tests, ESLint, and the production build.

## [0.1.0-attack-effects] - 2026-07-28

- Fixed Edgar's missing normal-attack visuals in solo showdown by adding exact per-hit presentation cues with attacker, target, and hit index.
- Reworked Edgar and Primo melee presentation ownership to be per fighter, preventing mirror matches and repeated showdown heroes from sharing or misdirecting effects.
- Restored Primo punch winds in showdown and added Edgar tether art, Primo Meteor warnings, and Spike Super's subtle flying projectile.
- Matched showdown Shelly dash scale and Primo jump height to their portrait-mode presentation.
- Audited all five heroes' normal, gadget, and Super presentation paths and added four regression tests; total coverage is now 115 tests in 17 files.
- Verified clean dependency installation, all 115 tests, ESLint, and the production TypeScript/Vite build.
- Browser verification was intentionally skipped because the user prohibited any further operation that could leave a persistent command waiting.

## [0.1.0-p5b] - 2026-07-28

- Added a startup mode selector and explicit `duel_1v1` / `solo_showdown` mode contracts. Mode switches destroy and recreate Phaser so portrait and landscape canvases cannot leak state into each other.
- Added a 2560 × 1440 ten-slot picker and ten-fighter all-versus-all battle with duplicate heroes, unique runtime IDs, seeded shuffled spawns, nearest-enemy targeting, P1 observation, and 1–10 placement tracking.
- Added a frame-rate-independent 90-second rectangular hard-boundary shrink, dynamic-bound object handling, outside mask/border rendering, and zero-size-region safeguards.
- Added P1 top-five victory audio and bottom-five failure audio, played only after the final survivor is known.
- Generated and integrated `arena-showdown-wide.png` at 2400 × 1240 in the existing light-green checkerboard style, retaining the centered translucent `@荒野小球对战` watermark.
- Synchronized stale Tick documentation/tests to the existing live configuration: 2000 ms attack cooldown, 60% throw lead, and 90 px mine-triangle outer radius.
- Added 13 P5B regression tests; the complete suite is now 111 tests in 16 files.

## [0.1.0-asset-layout] - 2026-07-26

- Moved Shelly, Edgar, and Primo active art/audio to `public/assets/characters/<hero-id>/`, alongside the existing Spike directory.
- Updated scene preload paths and asset tests; retained only arena art and shared music at the asset root.
- Removed 19 unreferenced legacy or superseded asset files.

## [0.1.0-p4b] - 2026-07-25

- Reduced the shared rectangle arena to `left=90`, `right=990`, `top=250`, `bottom=1600` and moved default spawns to `(315,925)` / `(765,925)`.
- Moved result actions into the `1600..1920` bottom safe zone; background and border remain map-bounded.
- Set Phaser FIT scaling to CENTER_BOTH and added P4B arena regressions. No hero, combat, AI, collision, range, visual-size, projectile-speed, or asset changes.

## [0.1.0-size-125] - 2026-07-25

- Increased all fighter body visuals and collision radii from 54 to 67.5 (1.25×).
- Increased body-bound dimensions: Shelly and Spike projectile radii/art, Edgar tether, Edgar/Primo jump height, and Edgar/Primo melee visuals.
- Kept independent Super/Gadget area radii, all damage, cooldowns, attack ranges, projectile speed/travel, AI, and assets unchanged.

## [0.1.0-hidden-round-seeds] - 2026-07-25

- Removed the visible battle seed and generate a new internal seed each round.

## [0.1.0-spike-super-low-white] - 2026-07-25

- Switched the active Spike Super field to the approved low-white asset variant.

## [0.1.0-spike-super-ground-layer] - 2026-07-25

- Moved the Spike Super field artwork below fighters, projectiles, and HUD.

## [0.1.0-spike-feedback-and-throw] - 2026-07-25

- Merged simultaneous combat float values, halved Spike Gadget trigger range, and added a subtle Spike Super throw trajectory.

## [0.1.0-spike-split-contact] - 2026-07-25

- Removed the extra Spike Gadget fan overlay and corrected direct-hit split geometry so separately simulated forward child spikes can physically collide.
- Added Spike split contact regression coverage.

## [0.1.0-spike-visual-correction] - 2026-07-25

- Replaced Spike's tiny full-sheet projectile thumbnail with a cropped supplied single needle; added supplied Gadget-fan and Super-field effects.
- Increased Spike normal attack cooldown from 1000 ms to 1100 ms.

## [0.1.0-spike-p4a] - 2026-07-25

- Added Spike assets, split projectiles, fan Gadget, Super field, and compact character-selection portraits.
- Added Spike normal and explosion audio cues; no Gadget audio was added.

## [0.1.0-edgar-striped-scarf-effects] - 2026-07-23

- Replaced Edgar's plain Graphics normal-attack lines with two transparent purple-and-white striped scarf PNG effects, one for each existing hit beat. The effects retain target-facing rotation, render behind the sole fighter body, and do not change combat behavior or any number.

## [0.1.0-edgar-attack-ghosting-fix] - 2026-07-23

- Removed the full-character Edgar normal-attack image and its per-hit `Image` instances, which caused duplicate fighter bodies and lingering visual remnants.
- Added `EdgarAttackVisualSystem`, which pre-creates two Graphics-only scarf effects, one per normal-attack beat. Effects are behind the sole Edgar ball and reset after 155 ms or immediately on death, jump, result, restart, or scene shutdown.
- No combat configuration changed: Edgar still has a 500 ms attack-sequence cooldown, 100 ms second-hit delay, 170 px attack range, 360 actual damage per hit, and 35% lifesteal.

## [0.1.0-edgar-attack-artwork] - 2026-07-23

- Superseded by the ghosting fix: the full-character attack montage is not loaded or retained in the project.

## [0.1.0-result-layer-and-black-hp] - 2026-07-23

- Raised the result overlay container above all battle artwork so fighter balls cannot overlap the winner panel.
- Changed the below-fighter HP label to pure black by removing its light outline.

## [0.1.0-compact-hud-and-shelly-cadence] - 2026-07-23

- Added a compact dark top-HUD card and raised charge labels/bars to use the space previously occupied by top health bars.
- Changed world-anchored HP values to black text with a light outline.
- Shelly normal-attack cooldown currently uses the configuration value of 1000 ms.

## [0.1.0-hero-audio-and-health-bars] - 2026-07-23

- Added user-supplied Shelly and Edgar OGG assets for normal attacks, supers, and victory lines.
- Replaced generic action cues with hero-specific normal/super cues; Edgar's two-hit normal attack emits two distinct punch cues.
- Moved health bars and HP labels from the top HUD to directly beneath their respective fighter.

## [0.1.0-shelly-super-no-slow] - 2026-07-22

- Removed Shelly super's slow configuration and its status-effect arguments at projectile creation.
- Added regression coverage that a full close-range super hit leaves the target without a status effect.

## [0.1.0-fixed-side-spawns] - 2026-07-22

- Added map-configured fixed initial spawns at the left and right sides of the rectangle arena.
- Kept SeededRandom for each fighter's initial direction; fixed the opening distance at 720 px to prevent immediate Shelly attacks.

## [0.1.0-melee-sfx-fix] - 2026-07-22

- Pre-create and explicitly dispose shared gun/melee sound instances in BattleScene.
- Increased Edgar's melee playback volume to `0.9` so normal-attack feedback remains audible.

## [0.1.0-combat-floats] - 2026-07-22

- Added target and passive-healing metadata to damage results.
- Added BattleManager combat-float events so each resolved hit is red and each actual Edgar-lifesteal or Shelly-passive heal is green.

## [0.1.0-attack-sfx] - 2026-07-22

- Added original `gun-attack.wav` and `melee-attack.wav` assets.
- Added consumable gun/melee attack cues from BattleManager and scene playback.
- Shelly normal/super attacks share one gun sound; Edgar's double normal attack shares one melee sound.

## [0.1.0-edgar-landing-sync] - 2026-07-22

- Moved Edgar's target-range landing correction into the active jump endpoint update.
- Removed the post-landing position write that caused the visual final frame and actual landing location to diverge.
- Added regression assertions for equality between the landed fighter coordinates and the active jump endpoint.

## [0.1.0-arena-audio-close-landing] - 2026-07-22

- Replaced the active arena texture with the newly provided light-green background.
- Added looping battle music and a victory cue that starts at battle end and is stopped after 6000 ms.
- Added Edgar `landingAttackGap: 112`; both super and successful scarf-gadget jumps are post-landing corrected to a safe, normal-attack-range position around the live target.
- Added automated coverage for audio asset wiring, victory duration wiring, super landing range, and gadget landing range.

## [0.1.0-visual-hotfix] - 2026-07-22

- Added 32-bit transparent Shelly and Edgar image variants. The checkerboard source background is removed only when it is edge-connected, preserving internal white character details.
- Updated `BattleScene` to load those variants directly.
- Raised HUD text above HUD graphics and moved the health and charge elements to distinct rows, fixing covered/crowded text.
- Added transparent-asset and HUD-layout regression coverage.

## [0.1.0-assets-followup] - 2026-07-22

- Added the four user-provided visual assets: Shelly ball, Edgar ball, Edgar scarf, and grass arena background.
- `BattleScene` now loads the arena and fighter art, masks the square RGB fighter sources to their collision circles, and draws the scarf tether from the supplied texture.
- Edgar super and successful scarf-gadget jump landings now align his subsequent movement vector to the target's velocity direction without changing his configured speed. Stationary targets retain the jump vector.
- Added regression coverage for both landing paths.

## [0.1.0-p2c1] - 2026-07-22

- 添加 JumpSystem、埃德加自动跳跃大招、锁定落点、空中无碰撞/不可命中与落地恢复。
- 添加互斥的 2980 直接伤害和 1485 范围伤害；大招不吸血、不通过伤害充能。
- 未实现围巾、拉拽或墙体锚点，P2C2 未开始。

## [0.1.0-p2b] - 2026-07-22

- 添加动作状态、DashSystem、StatusEffectSystem 与雪莉自动技能优先级。
- 添加雪莉 270 px / 220 ms 冲刺、九发超级霰弹和 30% / 1500 ms 可刷新减速。
- 大招与普通攻击视觉分离；减速环与冲刺缩放反馈。
- 未实现任何埃德加大招、妙具、跳跃或拉拽内容，P2C 未开始。

## [0.1.0-p2a] - 2026-07-22

### Added

- 将测试球替换为雪莉与埃德加，并在初始化时应用 1.5 倍全局速度倍率。
- 使用 16 ms 子步进稳定高速墙体、角色和弹道碰撞。
- 添加雪莉五发扇形普通攻击、埃德加两段普通攻击、实际伤害生命偷取与雪莉一次性低血量被动。
- 添加来源化 CombatSystem、SuperChargeSystem、GadgetChargeSystem 及 HUD 充能条。
- 添加 P2A 英雄、攻击、被动、充能与高速碰撞测试。

### Not implemented

- 未实现雪莉或埃德加的大招、妙具释放、跳跃、拉拽或任何 P2B/P2C 内容。

### Verified

- `npm ci`、`npm test`（6 个文件、32 项测试）、`npm run lint`、`npm run build` 均通过。
- 浏览器本地验证显示雪莉/埃德加、充能条和单个矩形场地，控制台无错误。

## [0.1.0-p1] - 2026-07-22

### Added

- 实现无追踪的种子化直线运动、矩形墙体反弹和圆形角色弹性碰撞。
- 添加射手球与近战球配置、接触/邻近/远程攻击判断、直线弹道、统一伤害与死亡结算。
- 添加实时血量 HUD、方向指示、碰撞压缩/闪白、伤害数字、可见子弹、获胜结算和重新开始按钮。
- 添加 14 项 P1 逻辑测试，覆盖墙体、角色碰撞、攻击、子弹、种子和战斗结束。
- 修正设计、平衡、运行与项目说明中关于追踪、保持距离、障碍物和超级技能的 P1 描述。

### Verified

- `npm test`：5 个测试文件、16 个测试通过。
- `npm run lint` 与 `npm run build` 通过。

## [0.1.0] - 2026-07-22

### Added

- 原地创建 Phaser 3、TypeScript、Vite、Vitest 与 ESLint 工程配置。
- 启用 TypeScript strict，并建立 `src/`、`tests/`、`public/` 基础目录。
- 创建 BootScene、BattleScene、ResultScene 及按设计分层的 P0 空壳模块。
- 创建角色、技能、对局配置类型和 `SeededRandom`；增加确定性与范围测试。
- 创建 1080 × 1920 自适应静态占位场景：竞技场、障碍占位、双方角色、顶部 HUD 与种子文字。
- 添加忽略依赖、构建、覆盖率、录屏与临时文件的 `.gitignore`。

### Verified

- `npm ci`、`npm test`、`npm run lint`、`npm run build` 均已实际成功运行。

### Blocked

- 当前执行环境没有可用的 `git` 命令，无法完成要求的 Git 初始化。

## [0.1.0-docs] - 2026-07-22

### Added

- 建立 GPT–Codex 协作文档基线。
- 明确项目为 1V1 AI 自动对战短视频游戏。
- 明确推荐技术栈为 Phaser 3 + TypeScript + Vite + Vitest。
- 建立唯一工程目录、执行边界和文档同步规则。
- 建立玩法架构、AI 状态、首版平衡数值和阶段验收标准。
- 创建 Codex 首轮任务单。

### Not yet implemented

- 尚未初始化正式源码工程。
- 尚未实现角色、AI、攻击、技能和胜负逻辑。
- 尚未添加正式角色美术和音效。
## [0.1.0-p2c2-hotfix] - 2026-07-22

- 修复 `ActionStateSystem` 错误禁止 `tethering` 启动，埃德加满充且距离合法时围巾妙具现在能够释放并消耗充能。
- 修复围巾命中后的状态转换：先结束 `tethering`，再启动跳跃，保证单一动作状态约束不阻断后续跳跃。
- 新增围巾释放和命中后跳跃的自动回归测试。
## [0.1.0-p2d] - 2026-07-22

- Phaser 画布改为挂载在 `#app > #game-container`，使用 `FIT` 和 `CENTER_BOTH`；全屏 CSS 移除默认边距并禁止无意义滚动。
- 新增统一 `GLOBAL_DAMAGE_MULTIPLIER = 1 / 3`，CombatSystem 对所有伤害以 `Math.round` 缩放一次。
- 普通攻击通过显式 `baseDamageForCharge` 保持大招命中充能节奏；生命偷取仍基于缩减后的 `actualDamageDealt`。
- 雪莉妙具充能时间调整为 8 秒，埃德加调整为 10 秒；新增 P2D 数值覆盖测试。
## [0.1.0-p2e] - 2026-07-22

- 画布居中改为 CSS 全视口 grid；Phaser 配置改为 `FIT` / `NO_CENTER`，消除双重居中机制。
- 新增 `Fighter.isAirborne`，大招与围巾命中后的飞行阶段均免疫弹丸；被跳过的弹丸继续飞行且不施加伤害或减速。
- 埃德加普通攻击序列冷却从 750 ms 调整为 500 ms；攻击仍按距离触发，保留双段、伤害倍率和吸血规则。
## [0.1.0-p2e-hotfix] - 2026-07-22

- HUD 右方角色显示名修正为“艾德加”。
- 雪莉普通弹按飞行距离销毁：最大为 486 px 攻击范围加一个 20 px 子弹直径。
- 为艾德加围巾妙具增加延伸/回收阶段的双层围巾线与端点动画反馈。
## [0.1.0-p3a] - 2026-07-24

- Added Primo (`primo`) with 13000 HP, 230 base speed, four-punch normal attack, Meteor gadget, and jump Super.
- Added CharacterSelectScene and explicit BattleSession selection handoff; replay preserves selections and reselect returns without page refresh.
- Added approved Primo image/audio assets and converted the supplied checkerboard preview to a transparent gameplay texture.
- Runtime damage and result identity now use per-side fighter instance IDs to support mirror matches.
- Increased Primo Meteor and jump landing radii from 190 to 247; added a lightweight Meteor landing animation, impact audio, and subdued red burn feedback.
- Added `primo-punch-wind.png` from the supplied reference, four-hit directional punch visuals, a distinct procedural Meteor explosion sound, and fixed Meteor landing coordinates/object cleanup.
- Replaced procedural Meteor audio with `primo-meteor-explosion.wav`, increased punch-wind presentation size, set Meteor radius to 210 px, and tightened both Shelly shotgun spreads by 15%.
- Set each fully extended Primo punch-wind cross-width to the 54 px fighter radius.
- Cropped the punch-wind's transparent canvas and versioned its texture key; fully extended visible width is now 64 px.
- Replaced the generated Meteor explosion WAV with the first 1.019 seconds of the user-supplied explosion MP3.
- Removed the purple/pink pointed beam from the active Primo punch-wind asset.
## [0.1.0-windows-launcher] - 2026-07-24

- Added Windows one-click start/stop scripts, a hidden VBS launcher, desktop shortcut creator, PID file management, and launcher/Vite logs without changing game runtime code.

## [0.1.0-p4c] - 2026-07-27

### Added

- Added Tick with 4800 HP, 330 actual movement speed, 560 normal range, and a 1200 ms cluster-grenade cooldown.
- Added a 500 ms thrown grenade and three independent mines at a 60 px-radius equilateral triangle; mines trigger on real collision or after 2200 ms and each deals 1360 base damage in a 75 px radius.
- Added Tick's automatic 200 px gadget: one second of 50% incoming damage, followed by a 1360 base-damage / 200 px blast and 130 px knockback.
- Added a single attackable 2000-HP Tick head at 427.5 px/s, nearest-enemy tracking, 4000 base contact explosion, early-kill cancellation, range-limited enemy priority, and normal/headless body switching.
- Added the user-supplied Tick images and four audio clips in `public/assets/characters/tick/`, plus mine, shield, explosion, head HP, and throw presentation.
- Added P4C regression coverage and fixed hero selection hit targets by attaching interaction to the visible portrait circles.

### Changed

- Increased Spike split-spike maximum distance from 190 to 237.5 (+25%).
- Compacted the five-row character picker to preserve future hero space.
- Fixed Tick mine edge contact: explosion damage now uses blast-circle versus fighter-circle intersection instead of requiring the fighter centre to be inside 75 px.
- Increased Tick head health from 1500 to 2000.
- Changed Tick's cluster-grenade destination from the target's current position to a configurable linear prediction equal to 70% of its 500 ms flight time.

### Verified

- Baseline before changes: 14 files / 86 tests, lint, and build passed.
- Local browser verification confirmed five selectable heroes, Tick-vs-Tick startup, transparent Tick art, and three-mine presentation without new runtime errors.
- Final verification after the mine-edge hotfix passed 15 test files / 97 tests, ESLint, and the production TypeScript/Vite build.
- Final verification after the Tick balance and prediction update passed clean dependency installation, 15 test files / 98 tests, ESLint, and the production TypeScript/Vite build.
