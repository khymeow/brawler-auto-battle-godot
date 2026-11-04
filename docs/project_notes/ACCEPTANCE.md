# P6 Godot验收完成（2026-11-04）

PASS：远程私有基线289文件核验；1814逻辑检查；649/43/92/36原生专项与17/19图；11组实机前后图；两场景本机60FPS余量；PCK及三模式包内GPU；219保护文件不变。BLOCKED（素材匹配）：未找到适用官方完整地面和技能序列，已完成允许的原生/沿用替代。具体PASS/FAIL/BLOCKED与限制见BrawlerAutoBattleGodot/docs/P6_DELIVERY.md。

# ACCEPTANCE.md

## 2026-11-04 P6阶段0准备

| 检查 | 结果 | 证据 |
| --- | --- | --- |
| 真实Godot工程/角色/模式/Git状态审计 | PASS | project.godot、主场景、master/13e8709/无Remote；未提交内容保留 |
| 修改前画面对照基线 | PASS | evidence/p6-before/captures.json，11张GPU图，seed77 |
| Godot当前功能基线 | PASS | 原1271/女枪299/训练244检查，未运行旧npm |
| 备份文件清单和本地安全归档 | PASS | .tools/p6-baseline-inventory.json，279文件约43.5MB；安全ZIP已备妥 |
| 新Private仓库、一次基线上传及验证 | BLOCKED | 网页仍要求GitHub登录，尚无仓库URL/提交哈希；连接器无建仓接口 |
| P6后续官方资源与美术改造 | 未开始 | 用户明确要求远程基线成功前不得开始，未跳过 |

本轮准备文件：CODEX_TASK.md、PROJECT_STATUS.md、TODO.md、CHANGELOG.md、ACCEPTANCE.md；.tools/p6_capture.gd、p6-baseline-inventory.json、p6-pre-art-baseline.zip、p6-pre-status.txt、p6-pre-working-diff.patch；Godot/evidence/p6-before内11张截图与captures.json，及忽略的Godot基线日志。没有修改游戏美术、代码或配置，没有执行Git提交或推送。

## 游戏视觉统一升级

| 项目 | 结果 | 证据 |
| --- | --- | --- |
| 大厅/三模式选角/路线/HUD/暂停/结算统一、素材实际接入 | PASS | polish-ui.json，16专项GPU图，visual_sources.json |
| 按最新反馈恢复原地图亮度和中央Logo | PASS | 三模式原arena纹理，polish-map-restore/最终GPU截图，弃用草地已撤回 |
| 真指针、焦点、滑杆端点、控件边界/无重叠、小窗口 | PASS | 648原生检查，540×960/1440×810/390×844/960×540 |
| 战斗/配置/技能未改、重绘不改状态或RNG | PASS | 23文件SHA256全部相同，三模式快照检查 |
| 原逻辑/女枪/训练回归、原图形/无死影 | PASS | 1271/299/244断言；17/19/15/19原图形，女枪92/训练36检查 |
| 安装/185旧测试/Lint/构建、PCK各模式 | PASS | npm ci离线成功、Verify/Build与包内启动，未新增解析错误 |

本轮无功能FAIL/BLOCKED。首次一张旧UI截图保存失败，重跑全通过；已有网页大包警告/历史跨引擎差异/缺失原版动画继续记录。主观审美、次要小字和听感待用户体验。完整文件清单及来源见BrawlerAutoBattleGodot/ART_POLISH.md、ART_POLISH_CHANGES.txt。

## 2026-10-28 觉醒女枪三发短间隔

| 项目 | 结果 | 证据 |
| --- | --- | --- |
| 发后等待300ms、截止前1ms禁止下一线、到期重瞄、三发循环 | PASS | musketeer_suite.gd新增sniper_interval，15项新增断言 |
| 普攻不受狙击等待影响、原穿线/首发规则 | PASS | 女枪299项回归，通过配置驱动的伤害检查保留用户2200 |
| 训练/原对战、导入/PCK与包内运行 | PASS | 244/1271项，Verify通过 |
| 安装/旧测试/Lint/网页构建 | PASS | 离线安装权限重试成功；185测试通过；大包警告保留 |

本轮未重新做GPU画面验收，无功能阻塞；0.3秒手感待用户体验。

本轮文件清单：BrawlerAutoBattleGodot/data/musketeer.json、BrawlerAutoBattleGodot/tests/musketeer_suite.gd、BrawlerAutoBattleGodot/evidence/musketeer-tests.json、BrawlerAutoBattleGodot/MUSKETEER.md、CODEX_TASK.md、PROJECT_STATUS.md、TODO.md、CHANGELOG.md、BALANCE.md、ACCEPTANCE.md、DECISIONS.md。仅在原工作区增量编辑，既有训练修改和用户2200普攻配置保留。

## 2026-10-28 训练模式

| 项目 | 结果 | 实际证据 |
| --- | --- | --- |
| 训练入口、单/多选、原女枪路线规则、同阵营唯一敌塔 | PASS | training-ui.json：36检查/15张真实GPU图；training-tests.json |
| 塔中央28000HP/220实际伤害/不移动/双方攻击 | PASS | 九路线自然攻击与实际塔弹命中检查，独立training.json |
| 独立复活、全灭不结束、新生命重置/无重复对象 | PASS | 两角色独立复活及十二轮九人同时复活，244专项逻辑检查 |
| 固定塔觉醒穿线/初始在线不连发、精英5秒/炮台 | PASS | 几何与自然运动、实机觉醒/炮台、复活后重新等待5秒 |
| 塔毁才完成、重开/返回、对象清理 | PASS | 逻辑与实际按钮交互，complete/restart截图 |
| 官方资源实际下载/导入/使用、透明/比例/路径 | PASS | 三PNG来源ID/CDN/哈希与GPU图，训练营图用于选人展示 |
| 正常对战/火枪手未破坏、解析与构建 | PASS | 原1271+284断言、17/19/19原图形回归、包内训练和双模式 |
| 安装、旧测试、Lint、网页构建 | PASS | npm ci离线、22文件185测试、Lint/构建；旧大包警告保留 |
| 官方炮弹/炮口/命中/塔毁独立序列 | BLOCKED | 本次Fan Kit检索未取得；原创程序效果/几何残骸已接入 |

完整机制、来源、实际测试范围与剩余限制见BrawlerAutoBattleGodot/TRAINING.md；静态检查未冒充实机检查。历史跨引擎差异与上一阶段缺失动态表情不因本轮验收通过而消失。

## 2026-10-28 火枪手双路线及后续修订

| 项目 | 结果 | 证据 |
| --- | --- | --- |
| 单入口二级路线、普通开局、三形态/专用HUD | PASS | musketeer-ui.json，原生窗口双模式与390×844/1366×768 |
| 三命中觉醒、独立狙击/连续穿线、三发循环 | PASS | musketeer-tests.json；常规运动12场景28发/28中 |
| 5秒精英、一次部署、可击毁无时限炮台 | PASS | 284专项断言；28秒实机图；敌方远程/近战可伤害 |
| 召唤物不给攻击者充能，死亡无灰影/残留 | PASS | 炮台/迪克头全来源测试；死亡图与删除实体逐像素相同 |
| 普攻1800与小幅种子预判、旧角色数值保留 | PASS | 两路线共享配置、可复现/幅度检查、旧7配置和54素材哈希 |
| 实际最终形态胜利表情与旧语音兼容 | PASS | 三形态表情/重开与原荒野语音配置检查 |
| 自动化及图形/构建 | PASS | 新284+92检查；42+1新对局；原1271断言/59局、185测试、Lint/构建；17UI/19特效；PCK四项启动 |
| 原版动态表情、普通表情匹配声音、炮台摧毁专用声 | BLOCKED | 本次未取得/未确认；官方静态图+气泡动画，缺失声音留空 |
| 主观听感与历史跨引擎逐帧等价 | 未宣布完成 | 音频技术路径已验证；历史3组差异记录保留，新召唤物规则为授权变更 |

完整来源、事件清单、样本对战统计、修改文件与下一步见BrawlerAutoBattleGodot/MUSKETEER.md。

## 2026-10-28 Fan Kit授权素材接入

| 检查项 | 结果 | 证据 |
| --- | --- | --- |
| 按用户已获授权说明仅本地接入 | PASS | 本轮仅下载/修改本地；无上传发布 |
| 8张官方PNG来源、哈希、透明角与加载 | PASS | data/fankit_manifest.json、vfx-gallery.json |
| 七英雄真实妙具、HUD、短暂施放图标 | PASS | 19张GPU截图；格斯普通命中不误播 |
| 状态/RNG隔离、数量上限、回收和重开 | PASS | vfx_gallery.gd实际检查 |
| Godot逻辑、完整对局、导出及包内双模式 | PASS | 1271断言、49局1v1/10局十人；Verify |
| 原工程安装、185测试、Lint和构建 | PASS | 实际执行；旧1.35MB构建警告保留 |
| 官方原版战斗序列直接替换 | BLOCKED | 扩大关键词/分类搜索仍未找到对应序列，当前官方新增为图标 |
| 上轮3组长时胜者差异 | FAIL | 本轮未改模拟，继续单独跟进 |

来源与本轮修改清单见BrawlerAutoBattleGodot/FANKIT_REVIEW.md；下一步取决于可用战斗资源和用户动态观感反馈。

## 2026-10-28 Godot战斗特效与美工

| 检查项 | 结果 | 证据 |
| --- | --- | --- |
| Fan Kit分类/战斗相关查询和来源记录 | PASS | ART_SOURCES.md；本轮官方新增0项 |
| 官方战斗特效直接集成 | BLOCKED | 本次未找到可直接使用序列，独立游戏素材许可未确认；已交付原创效果替代 |
| 七英雄攻击/技能画面、透明角色图 | PASS | evidence/vfx-*.png，12张实际GPU截图 |
| 表现不修改战斗状态/RNG、回收与重开清理 | PASS | evidence/vfx-gallery.json |
| Godot逻辑/完整对局/构建与包内启动 | PASS | 15组1271断言、49局1v1+10局十人，Verify通过 |
| 原工程安装、测试、Lint、构建 | PASS | npm ci离线成功；22文件185测试；约1.35MB大包警告保留 |
| 既有长时跨引擎完全等价 | FAIL | 上轮49组3组胜者不同，本轮未修改模拟 |

主观动态观感待用户体验。完整变更和命令见BrawlerAutoBattleGodot/VFX_REVIEW.md。

## 2026-10-28 Godot七英雄与原版功能迁移

| 检查项 | 结果 | 证据 |
| --- | --- | --- |
| 无常驻实色角色圆底、原版普通移动 | PASS | 七英雄GPU截图；非追敌回归 |
| 七英雄技能、双模式、选角、赛制、倍率、资源/缩圈/伤害榜 | PASS | full-tests.json、full-battles.json、full-ui.json |
| Godot逻辑与完整战斗 | PASS | 15组1271断言，49局1v1与10局十人均结算 |
| 7角色配置及54素材一致性 | PASS | legacy-audit.json |
| 真实图形、重开、暂停、镜像/系列赛、窗口适配 | PASS | 15张GPU截图与UI日志 |
| PCK构建及包内两模式启动 | PASS | 资源枚举缺图修复后无脚本/资源错误 |
| 原版离线安装、185测试、Lint、构建 | PASS | 实际执行；保留大包提示 |
| 相同种子完整时长跨引擎逐帧等价 | FAIL | 49配对22组全部检查点匹配、46组胜者匹配，仍有3组胜者不同 |
| 用户听感与手感 | BLOCKED | 待用户实际体验 |

差异原因未全部定位，不能宣称数值/轨迹已全时长完全等价。细节见BrawlerAutoBattleGodot/MIGRATION.md。

## 2026-10-27 Godot 第一阶段验收

| 项目 | 结果 | 证据 |
| --- | --- | --- |
| 旧工程定位、配置与15项资源一致性 | PASS | `BrawlerAutoBattleGodot/evidence/legacy-audit.json` |
| Godot4.7.2独立工程、两英雄完整规则 | PASS | 新工程 `project.godot`、MIGRATION、30组逻辑测试 |
| 伤害、普攻节奏、技能、被动、充能、跳跃免疫、碰撞和结束清理 | PASS | 381断言；100局全部击败结束 |
| 真实窗口战斗、结算、重开 | PASS | 桌面按钮实测及 `evidence/ui.json`、5张截图 |
| 暂停、反复重开、390×844/1366×768适配 | PASS | 图形测试实际尺寸记录 |
| Godot导入、PCK构建与构建后启动 | PASS | `tools/godot.ps1 -Action Verify` |
| npm ci、185旧测试、Lint、构建 | PASS | 实际执行；旧大包和8项依赖审计提示保留 |
| 用户听感/手感验收 | BLOCKED | 需用户实际体验；尚未声称完成 |

已明确差异：默认主动接敌、900ms暂定重定位、8ms步进、Godot RNG、连续弹丸扫掠。完整状态见新工程迁移清单；Windows独立EXE未制作，本轮交付可运行Godot工程和PCK。

## 2026-09-11 美术与 UI 验收

- [x] 主菜单展示现有英雄、模式说明与0%–200%伤害滑杆；拖出轨道仍可调整，200%端点实测通过。
- [x] 双方整卡选角、英雄预览和赛制选中标记同步；十人P1槽位切换不修改其他槽位。
- [x] 1v1显示头像、充能、计时和比分；三局两胜实际完成0:2，结果按钮未重叠。
- [x] 十人HUD拆分角色/对局状态，P1淘汰后继续观战。
- [x] 十人完整伤害榜与P1第6名结果实测，三个操作按钮分离；再来一局后旧结果消失并生成新战斗，控制台没有错误。
- [x] 390×844窄屏及1366×768横屏检查：一个Canvas、无滚动溢出、中心误差小于1px。
- [x] 现有地图、战斗与角色数值保持不变，22个测试文件/185项测试通过。
- [x] npm ci、ESLint、TypeScript与Vite生产构建通过。


## 1v1 赛制选择与三局两胜验收

- [x] 1v1选角界面提供“一局决胜”和“三局两胜”，默认一局决胜。
- [x] 一局决胜在首局结束后显示原有结算流程。
- [x] 三局两胜在顶部HUD持续显示双方比分，任一方先取得2胜时完成系列赛。
- [x] 三局两胜中间局不显示结算面板、不播放最终胜利音乐或胜者语音，并自动开始下一局。
- [x] 平局不增加任一方比分；再来一场和重新选角会从0:0开始。
- [x] 最终结算仅在分出系列赛胜负后显示，并展示最终比分。
- [x] `npm ci`成功；全量22个测试文件/185项测试、ESLint和生产构建通过。

## 单人荒野决斗角色音量验收

- [x] 普攻、技能、大招、命中/爆炸和角色胜利语音均通过统一入口按原音量的50%播放。
- [x] 普里莫流星爆炸及格斯/莫提斯胜利语音等独立播放入口没有漏改。
- [x] 1v1角色声音、背景音乐及胜利/失败结算音保持原音量。
- [x] `npm ci`成功；全量21个测试文件/180项测试、ESLint和生产构建通过。

## 主界面全局伤害倍率验收

- [x] 模式选择主界面显示0%–200%水平滑杆和实时整数百分比。
- [x] 默认保持原有1/3内部倍率，未调整时既有伤害数值不变。
- [x] 1v1和单人荒野决斗的新对局配置均携带当前倍率，切换模式及再来一局仍保留。
- [x] 0%结算为零伤害，200%结算为两倍基础伤害，所有结果继续四舍五入为整数。
- [x] 普通攻击充能基础值、治疗、移动及其他非伤害参数不被滑杆直接缩放。
- [x] `npm ci`成功；全量21个测试文件/179项测试、ESLint和生产构建通过。

## P5E Mortis acceptance

- [x] 两种模式均可选择莫提斯，十个槽位可重复选择。
- [x] 普攻胶囊扫掠可命中多人且单次每目标一次，命中单位不停、撞当前边界停止。
- [x] 5000 ms连续充能，任意普攻清零，强化冲刺距离翻倍且仅冲刺期间减伤35%。
- [x] 蝙蝠群使用202.5×337.5矩形，穿透、多目标单次命中、英雄实际伤害吸血；箱子与迪克头不吸血。
- [x] 妙具持续5000 ms并以基础冷却×0.5计算；普通状态冲刺后不自动索敌，只有妙具期间允许朝最近敌人追击。
- [x] 即使220 ms资源重定位缓冲已经结束，普通状态莫提斯面对身后的敌人仍保持原冲刺方向。
- [x] 全量21个测试文件/174项测试、ESLint和生产构建通过。
- [x] 能量块、箱子、动态缩圈和多实例状态已覆盖自动测试。
- [ ] 浏览器实际画面和控制台复核因Windows后台预览环境键冲突未执行；没有遗留服务进程。

## No automatic enemy movement steering acceptance

- [x] Enemy coordinates are not used to set ordinary fighter movement direction.
- [x] A nearby enemy only releases the box-stop state and restores the saved prior direction.
- [x] A fighter moving upward before stopping continues upward even when the nearby enemy is to its right.
- [x] Existing resource navigation, collisions, special skills, and explicitly designed summoned-unit tracking remain unchanged.
- [x] All 159 tests, ESLint, and production build pass.

## Showdown movement recovery and box melee cadence acceptance

- [x] A fighter stopped beside a box resumes full-speed movement when a live enemy enters normal-attack range.
- [x] A fighter with no resource objective and zero velocity receives a reproducible seeded movement direction.
- [x] Edgar box attacks emit and resolve hit 0 immediately and hit 1 after the configured 100 ms interval.
- [x] Primo box attacks emit and resolve four distinct hits at the configured 80 ms interval.
- [x] Delayed hits are cancelled when the attacker dies, the box is destroyed, or the target leaves normal-attack range.
- [x] All 159 tests, ESLint, and production build pass.

## Tick-head speed acceptance

- [x] Tick-head actual movement speed is 285 px/s, exactly two-thirds of the previous 427.5 px/s.
- [x] Runtime move speed and initial velocity magnitude use the same configured multiplier.
- [x] Tick body and Edgar movement speeds are unchanged.
- [x] All 157 tests, ESLint, and production build pass.

## Power-box attack visuals and Tick-head health bar acceptance

- [x] Edgar box attacks emit the same indexed scarf presentation events as fighter attacks and aim them at the box coordinates.
- [x] Primo box attacks emit the same indexed punch-wind presentation events as fighter attacks and aim them at the box coordinates.
- [x] Ranged box attacks retain their existing projectile presentation and the box receives no new bespoke impact effect.
- [x] Tick heads show a live health bar in solo showdown; both battle modes calculate it from runtime current/max health.
- [x] All 157 tests, ESLint, and production build pass.

## Showdown enemy priority and damage chart acceptance

- [x] A legal enemy inside normal-attack range is attacked before a locked power box.
- [x] The box remains the movement objective and becomes the attack target again when no enemy is in range.
- [x] Damage statistics include actual enemy health and shield damage and exclude power-box damage and overkill.
- [x] The result screen shows all ten runtime fighters as descending horizontal bars with names and integer damage values.
- [x] Duplicate heroes receive stable roster-order numeric suffixes and damage ties retain roster order.
- [x] All 155 tests, ESLint, and production build pass.

## Showdown overhead power indicator scale acceptance

- [x] The overhead power-cube icon is 72 px, exactly twice its previous 36 px size.
- [x] The count text is 40 px with an 8 px stroke, exactly twice the previous presentation values.
- [x] Icon/text spacing scales with the larger presentation and the group retains clearance above the fighter.
- [x] All 152 tests, ESLint, and production build pass.

## P5D expanded showdown and power economy acceptance

- [x] Solo showdown uses 3840×2160, arena bounds 120/3720/150/2010, center 1920/1080, and ten reproducibly shuffled scaled spawns; 1v1 dimensions remain unchanged.
- [x] The elapsed-time shrink reaches 1020/2820/615/1545 at 45 seconds and the exact center at 90 seconds at both 30 FPS and 60 FPS.
- [x] Every round creates exactly 15 reproducible 3000-HP boxes with boundary, box-spacing, spawn-spacing, and fallback-grid guarantees.
- [x] Projectiles, melee and wired area damage can damage boxes without lifesteal, Gus hit charge, status, knockback, ranking, or alive-count side effects.
- [x] A combat-destroyed box drops exactly one cube; a fighter death drops exactly one cube; shrink cleanup drops nothing.
- [x] Cubes are nonblocking, uniquely collected in stable runtime-ID order, have no cap, and are removed by pickup, shrink, result, or reset.
- [x] Each cube adds 10% base owned damage and 10% base max/current health linearly without increasing healing or shields.
- [x] Per-runtime overhead icons hide at zero/death and update independently for repeated heroes.
- [x] AI uses separate movement and attack objectives, stable 200 ms scans, and cube > box > normal movement priority while retaining enemy attacks during cube pursuit.
- [x] User-provided box and cube references are integrated as validated transparent project assets.
- [x] `npm ci`, 152 tests, ESLint, and production build pass.
- [ ] Browser visual/audio acceptance is blocked by safe detached-server startup failure; no persistent server remains.

## Gus projectile size synchronization acceptance

- [x] Gus normal and charged balloon collision radius is configured as 35 px.
- [x] Both battle modes derive Gus balloon display width and height from the live projectile radius.
- [x] At radius 35, the 1v1 display is 96 × 168 px and the showdown display is 84 × 148 px, preserving the prior aspect ratios.

## Edgar striped-scarf normal-attack acceptance

- [x] The first and second normal hits use distinct transparent purple-and-white scarf assets rather than flat color lines.
- [x] Neither effect contains an additional Edgar body; both remain behind the existing fighter ball.
- [x] Both effects retain per-hit target-facing rotation and object reuse without altering combat values or hit logic.

## Edgar normal-attack ghosting acceptance

- [x] The attack path never loads or creates an image/sprite containing a second Edgar body.
- [x] The existing Edgar ball remains the only fighter body during both normal-attack beats.
- [x] Exactly two reusable Graphics-only scarf effects are pre-created: left for the first beat and right for the second; each renders behind the fighter and resets after 155 ms.
- [x] Attack effects are cancelled on Edgar/target death, jump, battle result, restart, and scene shutdown.
- [x] Existing Edgar attack cadence, per-hit distance check, actual 360 damage, and 35% lifesteal remain covered by automated tests.

## Edgar normal-attack artwork acceptance

- [x] Superseded: full-character artwork is not used for attack presentation.

## Result-overlay layering and HP-value acceptance

- [x] The winner panel renders above fighter balls, projectiles, and other battle presentation objects.
- [x] HP values beneath fighters use pure black text without a light outline.

## Compact top HUD and Shelly cadence acceptance

- [x] The top HUD groups names, charge labels, and charge bars in a compact information card without the former empty health-bar region.
- [x] The HP number beneath each fighter is black with a light outline and remains readable over the arena.
- [x] Shelly normal-attack cooldown is configured as 1000 ms.

## Hero audio and fighter health-bar acceptance

- [x] Shelly normal attack, super, and winner line use their supplied audio files.
- [x] Edgar punch one, punch two, super, and winner line use their supplied audio files.
- [x] Each fighter health bar and HP number render beneath its ball and follow its position.

## Shelly super slow removal acceptance

- [x] A Shelly super hit deals its existing damage without adding a slow effect.
- [x] A close-range full nine-pellet super leaves the target with no status effects.

## Fixed side spawn acceptance

- [x] Shelly starts on the left and Edgar on the right at map-configured fixed coordinates.
- [x] Opening distance is outside Shelly's normal-attack range.
- [x] Each seed still produces reproducible, independently randomized initial movement directions.

## Melee audio acceptance

- [x] Edgar normal attack emits a melee cue once per two-hit attack sequence.
- [x] BattleScene owns and plays a loaded dedicated melee sound instance at an audible level.

## Combat floating-number acceptance

- [x] Every resolved damage event produces a red floating number.
- [x] Edgar normal-attack lifesteal displays its actual restored health in green.
- [x] Shelly's non-lethal one-time passive healing displays its actual restored health in green.
- [x] Simultaneous damage and healing remain independently visible.

## Shared attack sound acceptance

- [x] Projectile attacks use the shared gun effect once per action.
- [x] Melee attacks use the shared melee effect once per action, including Edgar's two-hit normal attack.
- [x] Sound cues are decoupled from damage calculation and covered by automated tests.

## Edgar jump visual/physics synchronization acceptance

- [x] Super and successful scarf-gadget jump endpoints are calculated before jump interpolation.
- [x] The final animated position and fighter landing coordinates are the same point; no post-landing snap occurs.
- [x] Existing attack-range, separation, damage, and follow-direction rules remain covered by tests.

## Arena audio and close-landing acceptance

- [x] The supplied light-green background is the active battle arena texture.
- [x] Battle music loops while the battle scene is active; victory music replaces it at result time and stops after 6000 ms.
- [x] Super and successful scarf-gadget jump landings place Edgar inside his 170 px normal-attack range while respecting the 108 px fighter separation.
- [x] Automated tests, lint, and production build pass.

## Transparent fighter art and HUD readability acceptance

- [x] Shelly and Edgar gameplay textures are 32-bit ARGB assets with transparent source-background corners and opaque character centers.
- [x] The battle scene loads transparent variants directly; collision geometry is unchanged.
- [x] HUD text is above its graphics and health/charge elements occupy separate vertical rows.
- [x] Automated regression tests, lint, and production build pass.

## Asset integration and Edgar landing follow-up acceptance

- [x] User-provided Shelly, Edgar, scarf, and arena artwork are project-local assets and are loaded by the battle scene.
- [x] Character artwork is circularly masked without changing collision geometry; the arena and scarf use their supplied textures.
- [x] Edgar super landing aligns its exit direction to the target's direction while preserving Edgar speed.
- [x] Edgar successful scarf-gadget jump landing follows the same rule; a stationary target preserves the jump direction.
- [x] Regression tests, lint, and production build pass.

## P2E 居中、跳跃免疫与埃德加近战修复验收

- [x] Phaser 使用 `FIT`、`NO_CENTER` 和 `game-container`；CSS 全视口容器负责唯一居中。
- [x] `isAirborne` 在大招和围巾跳跃飞行期间为真，围巾延伸与落地恢复期为假。
- [x] 空中目标不受普通/超级弹伤害、减速或弹丸销毁影响；落地后可正常命中。
- [x] 埃德加攻击序列冷却为 500 ms，双段、170 射程、实际伤害 360 与 35% 吸血保持不变。
- [ ] 浏览器精确中心误差验收：当前自动化浏览器无法访问本地 Vite，需在可访问本地服务的浏览器中验证三种窗口和 resize 的 `centerErrorX/Y <= 1 px`。
- [x] HUD 显示“艾德加”；雪莉普通弹在 506 px 飞行距离后销毁；围巾延伸具备可视化反馈。

## P2D 浏览器居中与首轮数值调整验收

- [x] Phaser 保持 1080 × 1920，使用 `FIT`、`CENTER_BOTH` 和真实 `#game-container`。
- [x] 页面根容器全屏居中、默认边距为零、溢出隐藏，未使用手工 translate 偏移。
- [ ] 浏览器人工验收：本地浏览器自动化无法连接 `127.0.0.1:4173`，需在可访问本地 Vite 的浏览器中确认多窗口居中、无滚动条与单一 Canvas。
- [x] 所有现有伤害来源通过 CombatSystem 的统一 1/3 倍率和 `Math.round`。
- [x] 普通攻击充能使用显式基础伤害贡献；大招、妙具伤害不提供伤害充能。
- [x] 雪莉妙具 8 秒、埃德加妙具 10 秒；生命、移速、射程、冷却与技能机制未改动。

## V0.1 工程初始化验收

| 检查项 | 标准 |
|---|---|
| 唯一工程 | 只存在一个受维护的 Git 工程目录 |
| 技术栈 | Phaser 3 + TypeScript + Vite + Vitest |
| 安装 | `npm ci` 成功 |
| 测试 | `npm test` 成功 |
| 构建 | `npm run build` 成功 |
| 规范 | `npm run lint` 成功 |
| 目录 | 按 `DESIGN.md` 建立基础模块，不把逻辑集中在单文件 |
| 页面 | 浏览器显示 1080×1920 逻辑画布并自适应窗口 |
| 占位场景 | 能显示竞技场、双方占位角色和顶部 HUD |
| 文档 | 状态、TODO、变更记录同步更新 |

## V0.2 AI 自动战斗 MVP 验收

- [ ] 双方均由 AI 控制，玩家不参与移动和攻击。
- [ ] 至少有坦克和射手两个原型。
- [ ] 两种原型的移动和交战距离有明显差异。
- [ ] 普通攻击具有冷却和命中判定。
- [ ] 远程弹体可被障碍阻挡。
- [ ] 生命值、伤害、死亡和胜负流程正确。
- [ ] 至少实现一个冲锋类超级技能和一个多弹道超级技能。
- [ ] 超级技能通过战斗行为充能。
- [ ] 对局最多 60 秒并能正确结算。
- [ ] 相同随机种子可复现关键逻辑结果。
- [ ] 无角色持续卡墙、原地抖动或死亡后继续行动。
- [ ] `npm test`、`npm run build`、`npm run lint` 全部通过。

## P1 矩形场地自动碰撞战斗闭环验收

- [x] 场内仅有一个封闭矩形竞技场，无障碍物和草丛。
- [x] 两个圆形角色由种子化位置与初始方向开始直线匀速运动。
- [x] 角色不寻找、追踪、转向、接近或远离敌方。
- [x] 墙体碰撞按坐标轴反转速度并修正位置。
- [x] 角色圆形碰撞会分离并交换法线速度分量。
- [x] 射手球在范围内发射不追踪的直线子弹；近战球只在新接触时攻击。
- [x] 攻击冷却、伤害、死亡、胜利者和战斗结束只处理一次。
- [x] HUD 显示实时生命值，结算层显示胜者、时长、种子与重新开始按钮。
- [x] 相同种子可复现初始位置和速度，不产生初始重叠。
- [x] `npm test`、`npm run lint`、`npm run build` 均通过。

## P2A 英雄基础、普通攻击与充能框架验收

- [x] 雪莉、埃德加配置与一次性 1.5 倍初始化移速。
- [x] 高速墙体、角色、子弹通过子步进稳定处理。
- [x] 雪莉五发扇形普通攻击及每发独立命中。
- [x] 埃德加两段普通攻击、后续段距离复检及普通攻击生命偷取。
- [x] 雪莉低生命被动只能在未死亡时触发一次。
- [x] 来源化实际伤害结果；仅 normal attack 伤害触发生命偷取与伤害充能。
- [x] 大招与妙具仅充能、HUD 显示充能和满充提示。
- [x] 未实现任何大招、妙具释放、跳跃或拉拽。

## P2B 雪莉妙具、大招与减速系统验收

- [x] 动作状态锁定、冲刺结束恢复与死亡阻止技能。
- [x] 妙具距离条件、冲刺边界与充能消耗。
- [x] 大招优先、九发独立弹丸、成功后清空大招充能。
- [x] 30% 可刷新、不叠加减速及速度恢复。
- [x] 未实现任何埃德加 P2C 行为。

## Codex 汇报格式

Codex 每轮结束必须使用下列格式：

```text
基线：PASS / FAIL
实现：PASS / FAIL / PARTIAL
测试：PASS / FAIL
构建：PASS / FAIL
Lint：PASS / FAIL
文档更新：PASS / FAIL
阻塞项：无 / 具体说明
```
## P3A acceptance

- [x] Selection supports Shelly, Edgar, Primo, including mirrors.
- [x] Battle uses one independent instance ID per side and replay/reselect cleans scene audio/objects.
- [x] Primo uses supplied transparent ball art, normal/super/hit/lead audio.
- [x] Normal, Meteor, jump landing and burn remain damage-system driven; Meteor warning is visual only.

## P4B arena and portrait-frame acceptance

- [x] Shared map arena is exactly `(90,250)–(990,1600)`, 900 × 1350, centered at `(540,925)`.
- [x] HUD is above `y=250`; arena art/border are map-bounded; result actions sit in `y=1600..1920`.
- [x] Fixed spawns `(315,925)` / `(765,925)` are in bounds, 450 px apart, non-overlapping, and reproducible for a seed.
- [x] Collision, jump, and projectile clipping regressions cover the new bounds; latest follow-up expands Spike split range to 237.5 px.
- [x] Logical canvas remains 1080 × 1920 with Phaser FIT/CENTER_BOTH.

## 25% fighter-size acceptance

- [x] All four bodies use a 67.5 px collision radius and a matching 1.25× sprite scale.
- [x] Shelly projectile, Spike projectile, Edgar tether, jump-height, and melee-effect dimensions are synchronized at 1.25×.
- [x] Edgar landing damage, Primo Meteor/landing, and Spike Super field retain their original independent radii.
- [x] Boundary, spawn, collision, and combat regression suite passes after the size change.

## Hero asset directory acceptance

- [x] Shelly, Edgar, Primo, and Spike each have a same-level `public/assets/characters/<hero-id>/` directory.
- [x] Character selection and battle preload paths use only the corresponding hero directory.
- [x] Unused legacy hero assets and obsolete generated variants are removed.

## P4C Tick acceptance

- [x] Tick appears in the compact two-sided picker and supports mirror matches.
- [x] A cluster grenade creates three distinct mines on an equilateral triangle; contact and 2200 ms expiry each destroy and independently resolve the mine.
- [x] A cluster grenade predicts a moving target by 60% of its 500 ms flight time while stationary targets remain centered and arena margins remain enforced.

- [x] A fighter whose collision circle touches a mine receives damage even when its centre remains outside the 75 px explosion radius.
- [x] Multiple mine collision bodies can independently damage the same enemy; the UI combines simultaneous damage floats.
- [x] The automatic gadget triggers at 200 px, reduces incoming damage by 50% for one second, always explodes, and changes the hit fighter's position and movement direction away from Tick.
- [x] The Super creates at most one 2000-HP head moving at 427.5 px/s, tracks the nearest enemy, and deals 4000 base contact damage.
- [x] Ordinary attacks and skills can damage the head; early death causes no explosion damage.
- [x] Attackers prioritize the head only inside normal range and return to ordinary targeting when it is outside range or dead.
- [x] Tick displays the supplied headless art only while a live head exists and restores the normal art on contact explosion, early death, replay, and reselection.
- [x] Tick uses the supplied normal, split/explosion, Super-release, and victory audio mappings.

## P5B mode selection and solo-showdown acceptance

- [x] Startup shows a mode picker; 1v1 and solo showdown use independent 1080 × 1920 and 2560 × 1440 Phaser configurations.
- [x] Switching or returning modes destroys the previous Phaser instance and does not retain arena, HUD, timer, slot, placement, or audio state.
- [x] Portrait 1v1 selection and battle remain functional and provide return-to-mode-selection controls.
- [x] Solo selection exposes P1–P10 in two rows, fixes P1 as the main observed slot, permits duplicate heroes, and assigns unique runtime IDs.
- [x] Ten seed-shuffled spawns are legal and reproducible; all fighters are mutual enemies and choose the nearest living enemy without P1 bias.
- [x] Existing Tick-head priority applies only while an opposing head is in attack range.
- [x] The live arena begins at `(80,100)–(2480,1340)`, reaches 50% at 45 seconds and center `(1280,720)` at 90 seconds, and does not pass the center.
- [x] Shrink timing is elapsed-time based, remains equivalent at 30/60 FPS, pauses with scene updates, stops on result, and never deals damage.
- [x] Moving hard boundaries correct fighters inward; zero-size bounds remain finite and skip impossible pair separation.
- [x] Projectiles, throws, mines, persistent fields, Tick heads, Meteors, and jump landing points consume the live arena rules.
- [x] P1 elimination records a placement and enters observation without ending the match; the final survivor locks placement 1.
- [x] P1 placements 1–5 select victory music and 6–10 select failure audio only after the full match result.
- [x] The 2400 × 1240 generated landscape background matches the small-map grass style and retains the centered translucent `@荒野小球对战` watermark.
- [x] Browser checks pass for mode entry, both pickers, both battle canvases, watermark, P1 marking, dynamic border/mask, and console errors.
- [x] Clean install, 111 automated tests, ESLint, and production build pass.

## P5C Gus acceptance

- [x] Gus appears in both selection modes with concrete 6600 HP, 220 base speed, and 780 normal-attack range; no runtime Tick/Spike configuration lookup supplies Gus values.
- [x] Every normal shot uses the seeded RNG for a prediction factor in 0–0.5, and predicted aim respects the current arena.
- [x] Balloon projectiles hit only the first legal enemy and are removed by range, static boundary, or live showdown boundary.
- [x] Hits one through three fill instance-owned charge; hit three creates no ghost, and the next legal hit creates one at the projectile contact point and resets charge.
- [x] A charged miss preserves all three cells and the charged state.
- [x] Multiple ghosts persist with runtime-owner IDs; only the owner can pick one up for 1600 capped health.
- [x] Shrink, owner death, result, replay, and scene cleanup remove ghosts without unintended explosions or cross-instance effects.
- [x] A ready Super remains held without a live close enemy or valid approaching enemy projectile.
- [x] Close-enemy range is 200; projectile threat uses a 320 px near radius and 500 ms relative closest-approach prediction.
- [x] Super grants a 5200 independent shield, linearly decays over 5000 ms, absorbs before health, and never converts natural decay into health damage.
- [x] Current shield greater than zero applies one 1.25 multiplier to Gus normal and ghost-explosion base damage before the global multiplier.
- [x] Super knockback is damage-free, affects all in-range enemies, changes their movement away from Gus, and resolves against the current boundary.
- [x] Gadget requires a physical enemy overlap with an owned ghost, then snapshots and independently explodes all owned ghosts exactly once.
- [x] Both scenes use the supplied Gus audio, transparent body/projectile/ghost art, yellow charged projectile, shield presentation, and three-cell charge bar above health.
- [x] 16 P5C regression tests and the global integer-value regression pass; the complete suite contains 132 tests in 18 files.
- [ ] Browser visual/audio verification remains intentionally unrun because the user prohibited operations likely to leave a persistent waiting command.

## Integer combat-value acceptance

- [x] Effective damage is rounded after the global damage multiplier.
- [x] Initial health, healing amounts, pre-damage health normalization, and resulting health are integers.
- [x] Gus shield decay, absorbed damage, and overflow health damage remain integral.

## Gus live shield-label acceptance

- [x] Portrait 1v1 displays the current integer shield amount in parentheses immediately to the right of each Gus world health bar.
- [x] Solo showdown displays the same value per Gus runtime instance and hides it on death.
- [x] Non-Gus fighters do not display a shield amount.
