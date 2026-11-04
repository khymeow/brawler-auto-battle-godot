> 用户复核后的新授权：用户已明确回复“可以提交github了我检查完毕”。此前“P6仅本地、不再提交”的限制适用于审阅前阶段，现允许把已复核的P6版本追加提交至同一Private仓库main。原基线保留，不强推、不发布Release；保留本地原master与其他未提交工作。

# P6 已确认的美术与版本决策（2026-11-04）

1. 本轮原始Godot只在新Private仓库备份一次；后续美术与资源不再提交/推送，保留原本地分支与未提交工作。
2. 官方资源按实际用途登记；能力图标不得当战斗动画、横幅不得当可行走地面。官方字体只覆盖其实际字形，中文明确fallback。
3. 未找到适用地面时允许原生SVG平涂近似，保留暗亮度与中央Logo，纯装饰不新增碰撞/草丛/伤害。原小球和219个战斗/素材文件保持。
4. 世界HUD只有非零能量才显示计数；真实护盾与减伤分开。结算突出P1名次而非误把冠军名次当P1。
5. 地面缓存一纹理、不加载未使用的大旧地图到GPU；资源反馈只观察状态，不写战斗、AI、随机数或数值。

# DECISIONS.md

## D-060：Godot竞技场主题与交互保持表现层独立

用户授权按审美优化UI/美术，2026-11-03开始。

- arena_theme集中颜色/字体/原生控件状态，arena_shell负责页面和HUD绘制，HeroCard/ModeCard继承原生Button以保留输入、焦点和可访问名称。交互只调用现有会话/对局入口，不修改战斗系统。
- 角色/技能/音效与女枪实际形态胜利表现沿用；所有原core/skills/data文件保持哈希。按用户后续明确反馈，实战必须使用原地图纹理、亮度和中央Logo；实际矩形竞技场与碰撞/出生/缩圈不变。
- 最终一张原创大厅图经内置imagegen生成、两SVG为代码原创，版本化保存在assets/ui；试用的新草地撤回删除。提示词/哈希/实际用途记录，原资产不覆盖，系统字体不复制分发。
- 色彩以深蓝灰、暖金、奶白为基底，青蓝/珊瑚表示阵营；按钮必须有悬停/按下/焦点/禁用反馈，声音标签反映当前状态。保持三种模式入口和火枪单入口路线规则。
- 使用实际GPU和原生输入测试验证界面，视觉测试不得改写模拟状态/RNG；在用户额度约束内完成后即交付，不为用完额度扩展玩法或下载无关资源。

## D-059：觉醒火枪手三发之间复用重新预瞄计时

日期：2026-10-28，用户要求增加较短间隔。sniperReselectDelayMs由16改为暂定300ms，发后等待再建立下一线，不新增普攻锁定或首发前摇；仍由原固定线穿入事件发射下一弹，间隔不是自动射击周期。保留用户自行调整的普攻2200与已有未提交工作。

## D-058：训练规则组件复用战斗，塔为主战目标、复活为新生命

日期：2026-10-28，用户训练模式完整任务。

- training模式独立配置/选人阵列，现有战斗/角色/技能/弹丸/伤害不复制。只有training启用显式player/tower阵营，召唤物继承owner；正常模式保留原敌我身份语义。
- 国王塔不列入角色目录，作为训练主战目标可以提供合法命中充能；召唤物继续不提供。塔28000HP/220基础伤害/不位移，220不乘玩家伤害倍率，防御仍生效；玩家继续使用已有倍率，0%可演示。其他暂定值集中training.json。
- 角色死亡1500ms独立重建Fighter，先移除本生命全部攻击/效果/召唤物引用。新的spawned_at供5秒精英解锁，原模式spawned_at=0保持既有触发。塔毁才结束，重开全新Battle。
- 训练专用接近/绕塔移动及大目标半径修正，不修改正常对战移动/技能数值；固定预瞄线不旋转，靠相对运动穿入触发。
- 已下载官方三图实际用于塔/选人展示/HUD。CDN显示版本与原始大文件区分记录；官方战斗序列本次未找到，原创粒子/残骸不可称原版动画。只本地，不上传发布。

## D-057：火枪手一个角色两路线，实体狙击与无时限炮台

日期：2026-10-28，用户完整任务及后续修订。

- 火枪手共享data/musketeer.json基础数据，由目录加载器派生两个路线ID；UI只显示普通火枪手入口再选路线。每局普通形态，觉醒与精英互斥，无虚构超级技能/妙具。旧七英雄配置不变。
- 用户最新值覆盖最初建议：所有形态普通攻击1800、狙击弹速18000、炮台寿命0表示无时限且不衰减生命；炮台仍可击毁，主人死亡/对局结束清理。普攻补偿/随机幅度等适配值集中配置并标记暂定。
- 觉醒使用主战角色真实普通弹命中，固定方向射线随角色平移，以连续相对运动几何判定由外进入，初始在线内不射；狙击独立于普攻，真实弹丸可躲、不可穿障碍，一线一发，无额外架枪或硬直。
- 统一can_charge_from仅接受主战角色：召唤物（炮台、迪克头等）受击不授予攻击者大招、格斯鬼魂或女枪觉醒进度。此为用户明确新增规则，旧Phaser对应交互不再是Godot该项验收规格；被动时间充能仍正常。
- 召唤物死亡不绘制尸体、灰影或地面阴影，删除所属弹道残留；其他主战角色原死亡表现不扩改。
- 胜利表现按角色家族/实际最终形态注册，荒野语音与皇室表情兼容。官方静态图的UI缩放不称原版动态表情；未确认匹配音效不强配。
- 用户授权只本地使用，不上传发布，不抽取客户端。来源/哈希、AI改绘和第三方音效与官方PNG分开记录；原始用户素材不打包进PCK。

## D-056：按用户官方授权说明本地接入Fan Kit，区分图标和战斗序列

日期：2026-10-28，用户已明确声明获得官方授权，仅本地运行、不盈利、不上传。

- 此说明更新D-055上一轮的素材授权等待状态；无需再次要求用户提供授权证明，按已说明范围接入公开官方素材，不上传、不发布、不抽取客户端。
- 官方新图标原文件保持不变，单独存于assets/fankit，来源/资产ID/哈希在data/fankit_manifest.json，与旧54项素材清单分开。Godot通过显式清单加载，兼容PCK。
- 图标只表示充能与真实技能施放，不作为弹丸、爆炸或攻击序列；本次没有找到可直接使用的战斗序列，不能用展示GIF或图标冒充。
- 施放提示最多20个、0.55秒回收，只读事件/状态并清局。格斯命中声音复用，因此妙具提示以充能消耗判断，不能把普通gus_hit当作施法。

## D-055：Godot战斗特效只读模拟状态，新增素材单独记录来源

日期：2026-10-28，依据用户攻击/技能美工优化与优先查找官方Fan Kit的授权。

- 特效集中在ui/battle_vfx.gd，读取已有事件和状态，使用独立RandomNumberGenerator；不得推进或写入模拟随机数、位置、伤害、技能计时。动画数值只约束显示，不改变命中范围。
- 粒子420、拖尾240、瞬时效果96的上限与短生命周期防止积累；每局开始清空并重置表现随机种子。取消重复的旧impacts队列。
- 保留现有已获准本地素材。Fan Kit可下载不等于独立游戏许可；本轮不新增官方下载、不提取客户端；新增程序特效为原创，来源记录在ART_SOURCES.md。若要加入官方新素材，需另有适用授权证据。
- 原长时间跨引擎一致性问题继续独立记录，视觉验收通过不能证明模拟已完全等价。

## D-054：Godot全功能迁移恢复原版规则，单独验收跨引擎等价

日期：2026-10-28，用户要求全部既有角色和功能迁移，所有逻辑遵循当前原版。

- 此授权覆盖D-053中Godot新增主动接敌的临时选择。删除pursuit/900ms重定位变体，普通移动和资源导航遵守D-047，追敌只保留原版明确技能例外。
- 七英雄数值以当前characters.ts为准，不采用过时历史表格；7配置和54素材自动核对。只复制所需原资产，不修改旧源码，不创建第二个旧工程副本。
- 角色图不加常驻实色底盘，盾/技能减伤状态环仍保留；图片与物理半径独立。
- 功能验收与跨引擎逐帧等价分开。移植原随机源、步进和命中规则，但保留完整差异报告，不因开局通过而声称全时长一致。当前3组胜者差异仍是未完成项，不能全部解释为已证明的精度问题。
- Godot导出包用显式资源清单加载图片，不能依赖源目录PNG枚举；构建验收必须启动包内两个模式。

## D-053：Godot重制独立工程与兼容边界

日期：2026-10-27，依据用户本轮重制授权。

- 新工程为当前仓库内独立 `BrawlerAutoBattleGodot/`，拥有自己的 `project.godot` 和必要资源，不依赖Phaser运行，不复制完整旧工程；Git仍使用现有仓库，不建立嵌套仓库，不修改工程外文件。
- 以最新源码和测试为主要依据，直接提取两英雄配置。历史文档中的54半径、28/42度、旧充能/攻速等不得覆盖当前67.5半径、23.8/35.7度与最新冷却。
- 对Godot项目，本轮用户明确要求主动接敌，因此D-008/D-047普通移动约束仅继续约束旧Phaser版本；Godot提供pursuit默认和legacy反弹对照。900ms重定位为暂定AI参数，不改变旧版角色数值。
- 使用8ms固定模拟步、Godot注入种子RNG及连续弹丸碰撞；同引擎同种子可复现，跨引擎结果不承诺相同。核心与场景解耦，统一伤害只缩放一次。
- 两种埃德加跳跃共用状态机，免疫限定于腾空的弹丸与旧近战判定，围巾延伸及落地恢复可中弹；落点按最新实现每步贴近目标，在插值前统一更新。
- 图形测试、完整对局自动测试和用户听感/手感验收分别记录，不将脚本或截图验证冒充主观体验。

## D-052：统一视觉组件独立于战斗规则

状态：2026-09-11，依据用户授权执行的表现层决策。

- `src/ui/VisualTheme.ts`集中定义主题颜色、字体、交互动画时长，以及背景、卡片、按钮、头像和竞技场边框。只生成Phaser表现对象，不读取或写入伤害、碰撞、AI与技能状态。
- 保留现有英雄/地图资产；代码装饰负责菜单层级和竞技场外框，头像等比例适配，战斗主体尺寸继续遵守原配置。
- 对战双方使用蓝/红身份色，金黄表示主操作、选中和就绪；结算层继续使用depth 100，1v1操作保持在y=1600–1920。
- 选角只刷新自己拥有的视图，不为一次点选重启整个场景；销毁按钮时清理其动画，滑杆订阅在场景退出时清理。


## D-051：1v1系列赛状态由会话层维护，结算只属于整场比赛

- 1v1提供`single`与`best_of_three`两种赛制，默认`single`。三局两胜以任一方先取得2胜为结束条件；平局不增加比分，继续生成下一局。
- 选角、赛制、左右胜场和已进行局数统一保存在`BattleSession`，不得放入Phaser对象。每一小局仍创建新的`BattleManager`并使用新种子，战斗状态不跨局继承。
- 三局两胜的比分显示在顶部HUD。未达到2胜时只短暂停留并自动重启战斗场景，不创建结算面板，也不播放最终胜利音乐或胜者语音；只有系列赛完成后才显示最终结算。

## D-050：单人荒野决斗角色音频统一使用50%混音系数

- 单人荒野决斗的角色普攻、技能、大招、命中/爆炸和角色胜利语音保留各自原有相对响度，再统一乘以0.5，避免不同角色的音效入口继续分散写死。
- 缩放只在`ShowdownBattleScene`的角色声音播放入口应用。1v1音频、战斗背景音乐以及胜利/失败结算音乐不受影响。
- 音量计算放在不依赖Phaser的纯函数中并限制到0–1，便于自动测试和后续统一调整。

## D-049：全局伤害倍率由主界面设置并显式注入对局

- 用户设置范围为0%–200%，主界面实时显示整数百分比；默认保留原有1/3内部倍率并显示33%。
- 设置保存在页面生命周期级`GameSettings`中，不放入Phaser场景实例。两个会话创建新对局时把倍率写入`BattleConfig`，保证切换模式、重选和再来一局读取同一设置。
- 所有伤害仍只在`CombatSystem`缩放一次并四舍五入；配置缺失时回退1/3，输入最终限制在0–2。治疗、移动及基础充能贡献不经过该倍率。

## D-048: 莫提斯使用独立冲刺与有向矩形技能系统

- 莫提斯不复用艾德加原地近战，也不使用角色ID字符串读取配置；其285基础移速、202.5/405冲刺距离、202.5×337.5蝙蝠矩形和855速度均作为具体值集中在自身配置中。
- 冲刺伤害使用逐步运动线段与角色圆形成的胶囊体，并用每次冲刺独立Set保证每目标一次；大招使用圆形目标与有向矩形的几何相交，并用每次大招独立Set保证每目标一次。
- 强化冲刺的金色效果只映射统一伤害管线中的0.65输入倍率，不创建护盾量；蝙蝠吸血只接受`fighters`英雄本体的`actualDamageDealt`，从结构上排除箱子和迪克头。
- 莫提斯普通状态遵守D-047“禁止普通角色自动索敌移动”：冲刺结束后保持冲刺方向，不因敌人位置自动转向。只有五秒妙具生效期间是明确特殊技能例外，可连续追击最近敌人；220 ms状态仅延迟箱子资源导航恢复。

## D-047: 普通角色禁止自动索敌移动

敌人位置只能用于攻击目标选择以及判断是否解除箱子站桩，不得用于设置普通角色移动方向。解除站桩时恢复角色最后一个非零方向；后续方向仍由既有资源导航、碰撞或特殊技能改变。无历史方向的异常零速度状态允许使用注入随机源生成一次兜底方向。

## D-046: 箱子站桩仅在无近敌时生效，多段攻击统一走时间轴

单人荒野决斗中，箱子目标不得永久接管角色移动。普通攻击范围内存在存活敌人时，资源系统保留箱子目标但解除停止状态并恢复角色此前方向；没有有效资源目标且速度为零时，优先恢复最后方向，无历史记录时才使用注入的种子随机源。

艾德加和普里莫对箱子的多段攻击不得在同一模拟步循环结算。第一段立即执行，其余段进入独立待处理队列，分别沿用角色配置的100 ms和80 ms间隔，并在执行时重新验证箱子和距离。

## D-045: 迪克头部速度使用角色配置系数

迪克头部仍以艾德加基础速度作为参照，但通过迪克配置的 `tickHeadMoveSpeedMultiplier = 2 / 3` 计算。应用全局1.5倍移动倍率后的实际速度为285 px/s；艾德加实际速度继续保持427.5 px/s。

## D-044: 近身敌人覆盖箱子攻击，伤害榜只统计敌方战斗单位

单人荒野决斗的资源移动目标与即时攻击目标继续分离。AI可以继续向箱子移动，但普通攻击范围内出现合法敌人时，战斗决策必须优先选择该敌人；敌人离开范围后才恢复攻击箱子。

伤害榜按运行时角色独立累计 `actualDamageDealt + shieldDamageAbsorbed`，不累计箱子伤害、请求伤害或过量伤害。重复英雄编号按选角槽位确定，榜单显示顺序按总伤害降序、同伤害按槽位顺序稳定排列。

## D-043: 单人荒野决斗资源目标与角色目标分离

状态：已确认  
日期：2026-07-31

P5D仅扩展单人荒野决斗。地图、出生点和缩圈参数由共享配置提供；1v1不读取能量箱或能量块系统。箱子与能量块由独立的 `ShowdownPowerSystem` 管理，Phaser场景只读取视图。

每名运行时角色分别保存能量块数量、基础最大生命和动态最大生命。攻击倍率在统一伤害入口按攻击者运行时ID计算一次；伤害派生的吸血/治疗会除去能量倍率，保证能量块不增加治疗。箱子使用独立中立伤害通路，不产生角色命中、吸血、充能、状态、击退或排名副作用。

AI状态明确拆成 `movementObjective` 和 `attackTarget`。有效能量块锁定优先于箱子，资源扫描按模拟时间每200 ms执行；追能量块时攻击目标仍为最近合法敌人，追箱子时攻击目标为该箱。

## D-042: 格斯弹丸贴图尺寸跟随真实碰撞半径

状态：已确认  
日期：2026-07-28

格斯普通与满充能弹丸共用配置中的真实 `projectileRadius` 作为碰撞和表现缩放的唯一尺寸来源。场景保留各自既有的图片宽高比例，并以原半径 17.5 时的显示尺寸计算每半径像素倍率；修改格斯 `projectileRadius` 后，1v1 与十人模式贴图自动等比例变化，不再另行维护固定显示宽高。

## D-041: 战斗伤害、治疗与生命值使用最近整数

状态：已确认  
日期：2026-07-28

基础配置可继续使用比例和倍率，但实际伤害在统一全局倍率后使用 `Math.round` 一次。角色初始生命、治疗量、受伤前生命基准与最终生命同样使用最近整数，防止生命偷取或比例治疗产生小数 HUD。格斯护盾每个模拟步的线性衰减值也取最近整数，使护盾吸收与溢出生命伤害保持整数。大招/妙具充能仍可使用小数，不属于伤害或生命值显示。

## D-040: 格斯状态按运行时实例归属，护盾进入统一伤害顺序

状态：已确认  
日期：2026-07-28

格斯配置直接写入审计后的具体数值：220 基础移速、780 普攻距离、200 大招近敌/击退范围和 130 击退距离，不通过其他英雄 ID 做运行时查询。每名格斯的命中充能和护盾保存在自己的 `Fighter` 实例，鬼魂使用 `ownerRuntimeId` 归属；拾取、妙具引爆、死亡和结果清理均按运行时 ID 隔离。

护盾是独立数值而非减伤倍率。战斗时间决定其 `5200 × (1 - progress) - absorbedDamage` 上限，统一伤害入口先扣护盾再扣生命。护盾大于 0 时，仅格斯所有的普通弹丸与鬼魂爆炸在全局 `1/3` 倍率之前乘 1.25。大招 AI 只接受 200 px 内活敌人，或 320 px 内正在接近/500 ms 最近接近窗口内预计进入碰撞圆的合法敌方伤害弹丸。

三格鬼魂充能属于世界血条上方的无数字表现：空格仅有淡边框且填充透明，部分充能为黄色，三格充满为红色。满充能弹丸与普通弹丸共用完全相同的透明轮廓和 Alpha，仅蓝/cyan 色域替换为黄/金色。

## D-039: 近战表现事件必须携带运行时身份

状态：已确认  
日期：2026-07-28

艾德加与普里莫的近战特效由战斗核心发出仅用于表现的事件，事件必须携带 `attackerId`、`targetId` 和 `hitIndex`。Scene 只能按运行时角色实例创建和复用特效，不得通过英雄类型查找“第一个同类英雄”或共享一套多人特效。该约束保证 1v1 镜像对局与十人模式重复英雄的表现不会串位，同时不让 Phaser 表现对象参与伤害结算。

## D-038: Aspect-ratio modes own independent Phaser lifecycles

Status: confirmed  
Date: 2026-07-28

`duel_1v1` keeps the existing 1080 × 1920 portrait configuration and `solo_showdown` owns a separate 2560 × 1440 landscape configuration. Returning to the mode picker destroys the active Phaser instance and clears its container before creating the next instance. Mode, arena, HUD, slots, placements, timers, and presentation objects therefore never depend on fighter count and never survive across incompatible canvases.

Solo showdown creates ten unique runtime fighters from P1–P10 slot data, permits repeated character IDs, and treats P1 only as the observed result subject. Spawn assignments are seed-shuffled, targeting uses the nearest living enemy with the existing in-range Tick-head override, and P1 receives no target or stat advantage.

Its live arena is a rectangular hard boundary calculated solely from battle elapsed time. It interpolates from `(80,100)–(2480,1340)` to center `(1280,720)` over 90 seconds, deals no damage, and stops changing at progress 1 without ending the match. Collision and transient combat objects consume the same bounds; when the rectangle becomes smaller than a body, fighters collapse safely to center and ordinary pair separation is skipped. The landscape background is a separate generated asset in the established light-green checkerboard style with the centered translucent watermark retained.

## D-037: Tick normal attack uses partial linear prediction

Status: confirmed  
Date: 2026-07-27

Tick's cluster grenade targets the enemy's current position plus its current velocity projected over 60% of the configured grenade flight time. With the current 500 ms flight this is a 300 ms lead. The ratio is character configuration and is clamped to 0–1; the projected landing point is still clamped to the mine-safe arena margin. This intentionally improves moving-target pressure without assuming that the enemy will keep the same direction for the entire flight.

## D-036: Tick mine damage uses circle intersection

Status: confirmed  
Date: 2026-07-27

A Tick mine triggers when the mine collision circle touches a target collision circle. Its explosion damage uses the same physical convention: the configured blast circle must intersect the target's collision circle. The target centre is not required to enter the blast radius, and no fixed number of mine hits or direct damage shortcut is permitted.

## D-034: Round seeds are fresh and hidden from the game presentation

Status: confirmed  
Date: 2026-07-25

Every BattleSession configuration creates a unique internal seed for that round, including a restart. The seed continues to initialize deterministic combat movement for the individual simulation, but it is not displayed in the arena UI.

## D-033: Spike Super uses the approved low-white field asset

Status: confirmed  
Date: 2026-07-25

The active Spike Super presentation uses `spike-super-field-low-white.png`. Its low-saturation white ground and central flare are substantially transparent, while the blue spikes and cyan boundary remain prominent. This is an asset-only presentation change with no gameplay effect.

## D-032: Spike Super field is a ground-layer effect

Status: confirmed  
Date: 2026-07-25

The active Spike Super field renders at depth 3: above the arena background but below fighter bodies at depth 5, projectile presentation, health bars, combat text, and HUD. It remains purely visual and does not change field collision or damage rules.

## D-031: Same-frame combat feedback is merged; Spike Super shows its throw

Status: confirmed  
Date: 2026-07-25

Presentation merges combat float events with the same fighter and kind within one rendered frame, preserving the summed value while leaving all combat resolutions independent. Spike Gadget activation maximum is 225 px. Spike Super's locked 500 ms flight displays a restrained straight guide and small parent-ball projectile before the supplied field starts; this trajectory is presentation-only and never changes the locked landing point.

## D-030: Spike direct-hit child origins use child contact geometry

Status: confirmed  
Date: 2026-07-25

When a Spike parent projectile contacts a target, its children start at the shared contact-side position shifted inward only by the parent-radius minus child-radius difference. This places the child centers on their own valid collision shell. Each child then moves and collides independently, so forward-facing children can naturally produce two or three hits while misses remain misses. No direct-hit damage count or fixed damage multiplier is allowed. Gadget presentation contains only the five real supplied-needle projectile views, without a separate fan-overlay light effect.

## D-029: Spike effects use their supplied images at action scale

Status: confirmed  
Date: 2026-07-25

Spike's normal parent, each independent split needle, Gadget fan, and Super field must render project-local versions of the user-supplied image assets. The split source is cropped to one visible needle before being assigned to each separate projectile; the Gadget source remains a one-shot five-needle visual; the Super source remains an active area visual. Artwork is presentation-only and does not replace independent projectile or field collision rules. Spike normal attack cooldown is 1100 ms; no other hero or global multiplier changed.

## D-028: Edgar normal attacks use transparent striped-scarf effect assets

Status: confirmed  
Date: 2026-07-23

Edgar's two reusable normal-attack visual objects use separate transparent PNG assets with a purple-and-white striped scarf, violet trail, and impact spark. They contain no character body, render at depth 4 behind the existing Edgar ball at depth 5, and rotate toward the target sampled by the existing combat beat. They remain presentation-only.

## D-027: Edgar normal attacks use Graphics-only scarf effects

Status: confirmed  
Date: 2026-07-23

At all times, the sole Edgar fighter body is the existing `edgar-ball` view. `EdgarAttackVisualSystem` owns exactly two reusable Phaser Graphics objects: a left scarf effect for the first normal hit and a right scarf effect for the second. Both render at depth 4 behind the fighter depth 5, never use a texture containing a character body, and reset after their short presentation duration or any battle/scene cancellation. Combat systems remain independent of this presentation output.

## D-026: Edgar normal-attack artwork is presentation-only

Status: confirmed  
Date: 2026-07-23

Superseded by D-027. The full-character montage is deliberately not used because it duplicates the fighter body.

## D-025: Result overlay is the top presentation layer

Status: confirmed  
Date: 2026-07-23

The winner panel must render over the complete battle presentation, including fighter art. It therefore uses scene depth 100. Fighter HP labels below the balls use pure black text without a stroke; these are presentation-only decisions.

## D-024: Compact charge-focused top HUD and slower Shelly normal attacks

Status: confirmed  
Date: 2026-07-23

Because health bars and values are world-anchored beneath fighters, the top HUD uses a single compact dark card for names and ability charge. World HP text is black with a light outline. Shelly's normal-attack cooldown follows the current character configuration of 1000 ms; no other combat values are changed by this presentation adjustment.

## D-023: Hero-specific audio cues and world-anchored health bars

Status: confirmed  
Date: 2026-07-23

User-supplied audio is mapped by hero action: normal attack, super, and winner line. Edgar's two normal hit beats use distinct punch audio. Sound remains outside combat calculation. Fighter health bars are world-anchored below each ball; top HUD remains responsible for names and ability charge only.

## D-022: Shelly super has no slow effect

Status: confirmed  
Date: 2026-07-22

Shelly's current super is damage-only: it does not apply slow. The generic status-effect system remains decoupled and may only be connected to a future ability through explicit authorization.

## D-021: Map-configured fixed opening positions

Status: confirmed  
Date: 2026-07-22

Opening coordinates are part of map configuration. The rectangle arena uses fixed opposite-side spawns to make the opening readable and prevent immediate ranged hits. SeededRandom remains responsible only for initial movement direction, preserving deterministic variety without randomizing spawn distance.

## D-020: Dedicated action-sound instances

Status: confirmed  
Date: 2026-07-22

BattleScene pre-creates one sound instance per shared action sound and explicitly disposes it on scene shutdown. This makes Edgar's melee playback independent from transient manager lookup while preserving one cue per attack sequence and keeping sound outside simulation rules.

## D-019: Floating combat text consumes resolved combat events

Status: confirmed  
Date: 2026-07-22

UI does not infer damage or healing from a fighter's net health change. CombatSystem and BattleManager expose resolved damage and actual healing events; BattleScene renders damage red and healing green. This keeps lifesteal and Shelly's passive visible even when they occur in the same simulation step as incoming damage.

## D-018: Shared action-level attack sound cues

Status: confirmed  
Date: 2026-07-22

Attack sounds are categorized by action type, not by projectile or damage instance. Projectile attacks share the gun cue and melee attacks share the melee cue. BattleManager emits cues; BattleScene consumes them, so audio remains presentation output and cannot alter simulation results.

## D-017: Edgar jump endpoint is the single landing source of truth

Status: confirmed  
Date: 2026-07-22

For Edgar's super and successful scarf-gadget jumps, the target-range endpoint is maintained on the active jump before interpolation. `JumpSystem` is the only component that writes the fighter's landing coordinates. This prevents a visual arc ending at one point and later logic relocating the fighter to another point.

## D-016: Battle/victory audio lifecycle and Edgar close-landing gap

Status: confirmed  
Date: 2026-07-22

The approved battle track loops only while `BattleScene` is active. On the first result it is stopped, then the approved victory track plays for a fixed 6000 ms maximum; cleanup is explicit on scene shutdown. Edgar's super and successful scarf-gadget jumps use a shared 112 px post-landing gap from the live target, which is inside the 170 px attack range while preserving at least 108 px center separation. This is not a damage or movement-speed change.

## D-015: Edge-connected source background removal and HUD depth contract

Status: confirmed  
Date: 2026-07-22

User-provided fighter art without alpha is converted only inside the project to an ARGB variant. Background removal is based on edge-connected, near-neutral white/grey pixels, which preserves enclosed white costume artwork. HUD labels render above HUD bars and use separate rows; visual layering never changes combat state or hit geometry.

## D-014: User-supplied visual assets and Edgar landing follow-up

Status: confirmed  
Date: 2026-07-22

Only the four assets supplied by the user are stored under the project-local `public/assets/` directory. Their display dimensions do not define simulation hitboxes. To support a requested post-landing chase feel without introducing target seeking, Edgar samples the target velocity only when a super or successful scarf-gadget jump lands, normalizes that direction, and applies Edgar's existing speed. A zero-length target velocity does not overwrite the jump exit direction.

## D-013：P2E CSS 单一居中与 isAirborne 免疫边界

状态：已确认  
日期：2026-07-22

画布由 CSS 全视口 `#game-container` 唯一负责居中，Phaser 仅以 `FIT` 缩放并使用 `NO_CENTER`。`isAirborne` 是弹丸免疫唯一来源：仅 JumpSystem 的飞行阶段为真，围巾延伸和落地恢复期不免疫。埃德加距离型普通攻击不使用 contact lock，攻击序列间隔为 500 ms。

雪莉普通弹的寿命使用已飞行距离，固定为普通攻击范围加一个弹丸直径；围巾动画仅表达现有 `tethering` 状态，不引入额外伤害或命中规则。

## D-012：P2D 使用统一伤害倍率并解耦大招充能

状态：已确认  
日期：2026-07-22

生命值伤害只在 CombatSystem 以对局配置的伤害倍率和 `Math.round` 缩放一次，倍率缺失时使用 `GLOBAL_DAMAGE_MULTIPLIER = 1 / 3`。普通攻击用显式 `baseDamageForCharge` 保存充能贡献，禁止由缩放后的伤害反推；生命偷取继续读取缩放后的 `actualDamageDealt`。画布缩放由 Phaser `FIT` / `CENTER_BOTH` 与页面全屏容器共同负责，禁止手工偏移。

## D-001：对局完全由 AI 控制

状态：已确认  
日期：2026-07-22

玩家不直接控制任何一方。玩家的角色是选择对局组合、观看结果和录制视频。

## D-002：首版采用 Phaser 3 + TypeScript + Vite

状态：已确认

原因：适合二维俯视角战斗、浏览器调试、模块化配置和 Codex 快速迭代。

## D-003：首版采用竖屏

状态：暂定确认

逻辑分辨率为 `1080 × 1920`，用于短视频画面。后续可增加横屏布局，但不作为 P0。

## D-004：角色与技能必须数据化

状态：已确认

角色属性不得写死在 BattleScene。增加角色时应优先增加配置和可复用技能组件。

## D-005：先做两个原型，不做完整角色库

状态：已确认

首个 MVP 只实现坦克和射手两个差异明显的原型；稳定后再加入刺客、控制型和具体角色适配。

## D-006：素材与战斗系统分离

状态：已确认

首轮使用几何占位符。正式角色素材由用户后续提供或替换，系统实现不能依赖具体图片尺寸。

## D-007：同种子可复现

状态：已确认

核心随机行为统一使用 SeededRandom，不允许在战斗逻辑中直接散落使用 `Math.random()`。

## D-008：P1 采用无追踪直线反弹运动

状态：已确认  
日期：2026-07-22

P1 角色只按出生方向匀速直线运动，并在矩形墙体及圆形角色碰撞时反弹。攻击不改变基础运动方向；不实现寻敌、朝向、追击、撤退、闪避、寻路或障碍物。

## D-009：P2A 使用初始化倍率、子步进与来源化伤害

状态：已确认  
日期：2026-07-22

全局速度倍率只在 Fighter 初始化时应用一次；BattleManager 采用 16 ms 子步进维持高速碰撞稳定性。伤害必须携带可扩展 sourceType，生命偷取和大招伤害充能只读取实际伤害，且仅 normal attack 来源可触发对应规则。P2A 中大招与妙具仅可充能显示，不可释放。

## D-010：P2B 动作锁定、冲刺与减速

状态：已确认  
日期：2026-07-22

动作状态单值管理；冲刺期间锁定新技能和普通攻击，并跳过普通角色碰撞。雪莉大招优先于妙具，成功才清空对应充能。减速以状态倍率计算，不直接乘除当前速度；大招伤害不充能且不触发生命偷取。P2C 未开始。

## D-011：P2C1 跳跃采用锁定落点和互斥落地伤害

埃德加起跳时锁定目标位置并裁剪到场内；空中不追踪、不可命中且不参与碰撞。落地只结算一次：直接 2980 或范围 1485，二者互斥；120 ms 后恢复移动。P2C2 围巾妙具未开始。
## D-012: P3A selection ownership and mirror-safe identity

Status: confirmed — 2026-07-24

Character selection is owned by BattleSession and passed as BattleConfig to the battle scene. Runtime entities use `left-<hero>` / `right-<hero>` IDs, so combat, charge, floating text and winner resolution never identify a fighter by character type. Primo's non-normal damage never grants Super charge; incoming effective damage gives Primo half-rate charge.

## D-013: P4B shared portrait arena bounds

Status: confirmed — 2026-07-25

The map configuration is the only source of arena geometry. It is fixed at `left=90`, `right=990`, `top=250`, `bottom=1600`, with fixed side spawns `(315,925)` and `(765,925)`. HUD is above the arena and result controls are below it. This is layout-only: no hero or combat configuration changes with an arena resize.

## D-014: 25% body-size synchronization

Status: confirmed — 2026-07-25

To preserve readability in the reduced arena, a fighter's displayed body and collision radius are one 1.25× contract: radius `67.5`. Dimensions directly attached to a body (ordinary projectile radii, Spike projectile radii, tether width, jump height, and melee visual effects) use the same factor. Independent area-effect targeting radii remain fixed, preventing a global body-size pass from unintentionally expanding field and Meteor coverage.

## D-015: Hero-owned asset directories

Status: confirmed — 2026-07-26

Every hero owns `public/assets/characters/<hero-id>/` at one common directory level. Hero-specific images and audio load from this directory, while arena and shared audio remain at the asset root. Superseded conversion outputs are removed after active loading paths and tests no longer reference them.

## D-035: Tick head is a real combat target

Status: confirmed — 2026-07-27

Tick's Super head reuses the core `Fighter` damage, projectile, status, collision-radius, and health contracts but is not one of the two match-winning fighters. It is targeted ahead of the owner only while inside an attacker's normal range. A killed head stops without explosion damage; a contact explosion and an early kill both end the Super and restore the owner's normal texture. This avoids per-hero fake damage branches and keeps ordinary projectiles and melee hits collision-driven.
