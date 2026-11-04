> 用户复核后的新授权：用户已明确回复“可以提交github了我检查完毕”。此前“P6仅本地、不再提交”的限制适用于审阅前阶段，现允许把已复核的P6版本追加提交至同一Private仓库main。原基线保留，不强推、不发布Release；保留本地原master与其他未提交工作。

# P6 当前状态：已完成本地美术整合与回归（2026-11-04）

- Private远程基线已成功备份并新裸拉取核验： https://github.com/khymeow/brawler-auto-battle-godot ，唯一提交692503617b4a385ce40025052d17aa180ac499ff，289个文件树逐项相同、fsck通过；原本地master/HEAD与Remote保留。
- [x] 原工程/资产审计与11张修改前GPU图；[x] 官方分类实际检索；[x] 两字体与单人荒野图标下载/导入/实际使用；[x] 原生地面/中央Logo/边界、世界HUD/箱子能量反馈、三模式选择/结算统一。
- [x] 11张同seed77修改后图；[x] Godot1271+299+244逻辑；[x] 649原生UI、43专项、92女枪/36训练检查、17UI/19技能画廊；[x] PCK构建/包内启动与三模式GPU运行；[x] 219原core/skills/data/assets哈希不变。
- [x] 两场景各600真实GPU采样，P6平均4.33/4.97ms，P95为5.39/7.79ms，均无超过16.67ms帧；本机60FPS有余量，不作全设备保证。
- 本轮首次字体无头导入曾原生异常退出，经实际图形导入后后续检查通过；一次测试工具热换渲染器卡住的采样已排除并独立进程重测。官方完整地面/战斗序列未匹配，依允许方案近似/沿用；主观美术/声音与极端拥挤世界姓名仍需体验，历史跨引擎差异未扩改。
- 完整A–F验收、来源与限制：BrawlerAutoBattleGodot/docs/P6_DELIVERY.md；全部前后对照：BrawlerAutoBattleGodot/evidence/p6-compare.html；本轮文件清单：BrawlerAutoBattleGodot/P6_CHANGES.txt。
- 阶段0以后无commit/push/sync/release，美术代码资源全在本地，原未提交工作保留；没有执行旧Web/npm或新建第二套游戏。下方“等待登录”为已解除历史记录。

# PROJECT_STATUS.md

## 2026-11-04 P6阶段0：准备完成，远程备份尚未完成

- 已确认正在开发的Godot工程与主场景、现有九路线/三模式、90秒矩形缩圈及15箱/能量机制；未操作旧Phaser源码或执行npm。
- 已保存11张真实GPU修改前截图至BrawlerAutoBattleGodot/evidence/p6-before；Godot原1271、女枪299、训练244检查通过。279个必要Godot文件约43.5MB的清单/哈希和本地安全ZIP已准备在.tools，排除缓存、构建、截图和旧Web；原未提交修改保留。
- GitHub连接器账号可访问，但没有建仓接口；新建仓库网页当前仍要求登录。用户已收到登录请求并打开页面，待其完成。未创建仓库、未生成基线提交、未推送；原master/HEAD与Remote未改。
- 自动审批拒绝读取本机GitHub凭据账号列表；未绕过。按P6先验证远程基线的硬性顺序，未开始下载新官方资产或修改美术。继续条件：正常网页登录成功后创建Private仓库、一次基线提交/上传并核验；之后所有美术只在本地。

## 视觉统一升级（2026-11-03开始）

- 当前Godot界面已统一为竞技场大厅主题：原创大厅插画、模式卡、双方网格英雄卡、十人位置卡、训练队伍栏/路线已选提示、生命/充能/计时HUD、暂停与声音状态、胜者和伤害榜、窗口图标。按用户随后反馈，三模式战斗地图已恢复原图、原亮度与中央Logo，正常操作入口和路线规则保留。
- 新增arena_theme/arena_shell/hero_card/mode_card表现组件；修改app界面编排、legacy_view/training_view与工具入口。开始时已有core/skills/data共23文件哈希全部相同，未改角色数值/战斗/随机数；保留用户2200普攻、300ms狙击及训练未提交修改。
- 最终接入内置imagegen原创大厅一PNG、原创图标/滑杆两SVG；试用的新草地按反馈撤回并删除，原地图从未覆盖。未替换角色资产，无新第三方下载或上传。完整提示词/哈希见data/visual_sources.json。
- 实际通过新648项原生输入/边界/绘制隔离检查与16GPU图，原1271/299/244逻辑、185旧测试/安装/Lint/构建；17原UI、92女枪UI/19图、36训练UI/15图、19特效图，PCK及包内模式启动。
- 主观美术/次要小字/听感待体验；既有大包警告、历史跨引擎差异及官方动画缺失未扩改。详情与本轮文件清单见BrawlerAutoBattleGodot/ART_POLISH.md、ART_POLISH_CHANGES.txt。

## 2026-10-28 觉醒火枪手三发间隔

- 按用户要求，将data/musketeer.json的sniperReselectDelayMs由16调整为暂定300ms：每发狙击后等待0.3秒再创建下一条预瞄线，随后仍须合法穿线才发射；首发、普攻和移动无额外等待。保留用户工作区已有普攻2200及训练模式等修改。
- 实际通过：火枪手299断言（新增15项间隔/边界/三发循环/等待可普攻检查）、训练244、原对战1271；Godot导入/PCK构建及菜单/双模式/女枪/训练包内启动；离线安装、185旧测试、Lint/网页构建通过。首次离线安装遇沙箱EPERM，获工具授权后重试成功；旧网页大包警告保留。
- 本轮仅配置节奏及对应测试/文档，未重复进行GPU画面验收；主观节奏可体验后继续调sniperReselectDelayMs。

## 2026-10-28 独立训练模式

- 已在现有Godot工程接入主菜单训练入口、1–9路线多选、单火枪手入口/路线弹窗、同阵营自动战斗、唯一中央国王塔。复用原Fighter/索敌/技能/弹丸/伤害；正常双模式与角色配置未覆盖。
- 塔28000HP、220基础伤害、禁止移动/击退，最近玩家目标；训练独立配置含暂定1000ms间隔/1450射程。玩家沿用倍率，塔不乘玩家倍率。近战/跳跃按塔实际体积适配；环形分散出生、独立1500ms复活、新UID/清旧生命对象，精英按新生命存活5秒；塔毁才完成，重开全重置。
- 开发前检查现有资产并实际访问官方Fan Kit和媒体中心；下载/导入并使用Royal Arena King国王塔、Boot Camp Arena选人展示和Blue Crown 1 HUD三图，来源/ID/CDN/哈希记录。Projectile/Impact与受击/摧毁序列未找到，复用原创特效/几何残骸，未更换女枪图或表情。
- 已实际通过244训练逻辑检查、36原生图形检查/15截图（1440×810/960×540）；原1271断言/完整对局、284火枪手断言、17原UI/19女枪UI/19特效、PCK包内训练及原双模式；离线安装、185旧测试、Lint和构建通过。
- 未完成：原版塔战斗/摧毁序列缺失，当前原创效果；主观美术/声音和暂定参数待体验；旧1.35MB包警告与历史3组长时跨引擎差异保留。入口、机制、实际资产与验收见BrawlerAutoBattleGodot/TRAINING.md，完整文件清单见TRAINING_CHANGES.txt。

## 2026-10-28 火枪手双路线及用户后续修订

- 在当前Godot工程增量加入火枪手共享基础配置、觉醒/精英两个路线。双模式先点一个普通火枪手入口再开路线弹窗，开局同普通形态。旧七英雄数值/旧Phaser源码/54图音均未修改。
- 普攻1800基础伤害、轻量种子预判；觉醒只由主战角色真实普通弹三次命中触发，3发18000弹速实体狙击，方向固定/起点跟随/相对连续线外进入检测，不锁移动/普攻，可重复觉醒。
- 精英存活5秒变身，AI前方合法部署一次，1秒准备与落地范围伤害；炮台独立4200HP/自动射击/敌方可攻击/主人伤害榜。按最新要求取消计时和生命衰减，主人死亡、被击毁和对局清理仍移除。
- 全部召唤物（含迪克头）受击不给攻击者大招/鬼魂/觉醒进度；死亡不绘制灰色尸体/阴影，并清理所属弹道残留。炮台与迪克头死亡图与直接删除实体的画面逐像素比较通过。
- 三张小球由用户本地ZIP/合图加原角色风格，经内置imagegen适配，原始与加工素材分开；4张官方Fan Kit PNG用于炮台和三形态静态表情，11项指定第三方档案OGG已接入，来源/ID/哈希记录。胜利表现按实际最终形态配置，旧荒野胜利语音保留。
- 实际通过：原1271断言/59局；新增284断言/42局双人+1局十人；92项原生图形检查/19张截图；原17张UI与19张特效；PCK菜单/双模式/包内精英变身+炮台=1；原离线安装、185测试、Lint、构建。常规移动狙击测试12场景28发/28中，不声称所有实战必定命中。
- 当前限制：未取得完整原版动态表情，使用官方静态PNG+原创气泡动画；普通表情对应声未确认、炮台摧毁专用声未找到，未硬配。音频可解码/播放事件/静音已验证，主观听感待用户体验。旧1.35MB大包与历史逐帧对照未完全解决；无独立EXE。
- 配置、来源、声音事件、样本胜率、图形证据、修改清单见BrawlerAutoBattleGodot/MUSKETEER.md与MUSKETEER_CHANGES.txt；本轮仅本地保存，无上传发布。

## 2026-10-28 按用户官方授权说明接入Fan Kit

- 用户已明确声明获得官方授权，限定仅本地、不盈利、不上传。按此范围继续，无需重复提供证明；未进行网络发布或客户端提取。该说明替代上一轮“等待授权”的阻塞判断。
- 实际从官方公开CDN下载8张PNG：通用超级技能和7英雄妙具图标；原文件、官方资产ID、页面/CDN地址、SHA-256及用途均记录在data/fankit_manifest.json。
- 改善双人充能HUD、十人P1技能显示与0.55秒施放图标提示，保持透明通道和图片比例；格斯通过只读充能消耗判断妙具，避免普通命中误播。没有改移动、AI、命中、技能参数、伤害或核心随机数。
- 扩大到projectile、explosion、vfx、particle、shockwave、scarf、attack、trail、hit等查询及角色Gadgets分类；本次仍未找到可直接使用的弹丸/挥击/爆炸序列，未用图标冒充原版战斗动画。现有原创战斗特效保留。
- 实际通过：8素材哈希/透明角验证、7英雄真实妙具触发、19张GPU截图、表现只读/回收检查；Godot1271断言、59局完整对战、PCK和双模式启动；原离线安装、185测试、Lint和构建。大包警告与既有3组长时胜者差异保留。
- 具体来源、当前限制及修改文件清单见BrawlerAutoBattleGodot/FANKIT_REVIEW.md。后续如有官方战斗特效资源包，可继续替换对应动画；本轮没有声称已经获取这类序列。

## 2026-10-28 Godot攻击与技能美术优化

- 检查了Supercell Fan Kit的Animations分类与attack/effect/bullet搜索；本次未发现可直接使用的战斗特效序列。官方政策未授予使用角色制作独立游戏的许可，本轮没有下载或新增官方资产，详细来源见BrawlerAutoBattleGodot/ART_SOURCES.md。
- 使用现有已获准本地素材与原创Godot绘制效果，增强枪口闪光、圆头弹丸/渐隐拖尾、近战挥击、命中闪白/火花、跳跃落点、陨石预警/拖焰/爆炸、冲刺、护盾流光、地雷临爆提示及鬼魂闪光；伤害/治疗浮字错位避让并加阴影。透明角色图没有恢复实色圆底。
- 特效使用独立随机源，限量并自动回收，重开清空；核心战斗、AI、伤害、技能参数与原版资源文件没有修改。
- 实际通过：离线npm ci、185旧测试、Lint、TS/Vite构建；Godot15组1271断言、59局完整对战、PCK及包内菜单/双模式启动；12张特效GPU截图和表现层不改战斗/RNG检查。原1.35MB构建警告保留，离线安装不作为漏洞审计。
- 上轮跨引擎长时对照的3组胜者差异仍未解决；美术主观效果待用户体验。本轮验收与修改清单见BrawlerAutoBattleGodot/VFX_REVIEW.md。

## 2026-10-28 原版全部既有功能迁移与圆底修复

- 在现有Godot目录原地扩展到雪莉、艾德加、普里莫、斯派克、迪克、格斯、莫提斯全部技能路径；复制并逐字段核对7角色配置、SHA-256核对54项原素材。旧Phaser源码、测试、资源、包配置及锁文件未改动。
- 去除常驻红/青圆底，直接显示透明角色图。删除第一阶段主动接敌和900ms重定位实现，恢复原版普通反弹、资源导航和妙具限定追敌；移植Mulberry32、原16ms子步进/余量和原圆形弹丸命中顺序。
- 已迁移模式选择、0%–200%倍率、双边七选角/镜像、一局/三局两胜/自动续局/比分、十人槽位/洗牌/90秒缩圈/15箱/能量成长/名次/P1观战/伤害榜、音频与十人50%角色混音。
- 实际通过：Godot15组1271断言、49局完整1v1、10局完整十人、15张GPU图形验收、双窗口适配、PCK构建及包内菜单/1v1/十人启动。修复了包内资源目录枚举无法加载PNG的问题，改为asset_manifest显式加载。
- 原工程离线npm ci、185测试、Lint与TS/Vite构建通过；原约1.35MB大包提示保留。离线安装的漏洞输出不作为审计结论。
- 未通过项：49配对相同种子开局0/16/1000/8000ms的HP一致、位置误差均<0.1px；长时仅22组所有检查点匹配，46组胜者匹配，3组胜者不同。已修正镜像近战队列倒序，其余差异尚未全部定位，不能保证逐帧等价或将原因全部归于浮点精度。
- 功能路径已迁移，用户听感/手感及长时等价仍待跟进；独立EXE未制作。运行目录不变，见Godot README/MIGRATION/CHANGED_FILES。实现已本地提交，未推送。

## 2026-10-27 Godot 第一阶段：雪莉与埃德加

- 当前最新交付为 `C:\brawler_auto_battle_docs\BrawlerAutoBattleGodot`，独立 `project.godot`，Godot实测4.7.2 stable；引擎从用户已有压缩包解压至忽略目录 `.tools/godot`。旧Phaser业务源码、测试、原资源和锁文件未修改。
- 已迁移全部两英雄配置，15项复用资产SHA-256一致。雪莉五发/九发、8秒冲刺、2340被动；埃德加500ms双段、35%实际伤害吸血、500ms超级跳跃、10秒围巾妙具及380ms共享跳跃已实现。
- 腾空状态统一免疫弹丸；围巾延伸与落地恢复可受弹丸伤害。落点遵循最新源码动态修正至目标112距离，直接/范围落地伤害互斥。
- 核心GDScript使用与场景分离的RefCounted模块；技能独立，AI行为层独立，8ms固定步进、统一伤害与种子可复现。默认主动接敌，另保留legacy反弹。新AI900ms重定位为暂定参数；Godot RNG及扫掠弹丸检测与旧版有明确差异。
- 实际验证：30组/381断言、100局（各模式50种子）全部通过且全部击败结束；图形测试5张截图、暂停与3次重开、390×844/1366×768通过；真实桌面观察战斗结算并点击模式重开；PCK构建与打包后主场景启动通过。
- `npm ci`成功，22文件/185旧测试、Lint与TS/Vite构建通过。首次npm沙箱DNS失败、首次Vitest系统临时目录EPERM均已通过网络重试及仓库内TEMP解决。当前依赖审计8项（3 moderate/5 high），旧大包提示保留。
- 剩余限制：主动接敌局约8秒，可能早于妙具充满；legacy平均20.75秒并自然触发全部技能。音量听感和手感仍需用户体验。没有安装Windows导出模板，因此交付可启动工程及已验证PCK，未生成独立EXE。
- 已做本地阶段提交，未推送；原仓库无历史提交且旧文件均未跟踪，本轮没有擅自纳入整个旧工程。运行与完整修改清单见新工程README、MIGRATION、CHANGED_FILES。下方均为历史记录。

## 2026-09-11 游戏美术与 UI 优化

- 主菜单、两种选角页统一深蓝竞技场主题，青蓝/珊瑚红区分对战双方，金黄突出主操作与选中项；增加原创代码绘制的背景纹理、卡片描边和轻量交互反馈。
- 主菜单使用现有英雄图展示模式；伤害滑杆可拖出轨道继续调整，松开和离开游戏区域结束拖动，场景退出清理订阅。
- 1v1改为双列整卡选角，实时预览英雄与定位，赛制选择原地更新；十人模式保留独立槽位与循环选角，放大头像和文字。
- 两种竞技场增加装饰边框；1v1增加对局计时、头像HUD和满充金色提示；十人HUD拆为P1状态与对局状态两区。结算采用一致的主次按钮，1v1按钮保持在底部安全区域，十人伤害榜与结果面板使用暗色遮罩。
- 只调整表现与选择交互；英雄配置、AI、伤害、碰撞、技能、地图图片和声音未改动。
- 当前目录原本没有Git元数据，本轮已在原目录成功初始化，未创建第二个工程或提交文件。
- `npm ci`成功；22个文件/185项测试、ESLint和TypeScript/Vite生产构建通过。已实际复核主菜单、滑杆200%端点、双模式选角、1v1三局两胜0:2最终结算与十人战斗。390×844及1366×768均只有一个Canvas、无溢出且中心误差小于1px。
- 既有提示：依赖审计17项（3 moderate、14 high）；生产JS包约1.35MB，超过500kB提示。依赖升级与分包不在本轮视觉任务中。
- 十人伤害榜、P1第6名结算与再来一局已实测通过；浏览器控制台错误记录为空。完整修改清单和验收证据见`UI_REVIEW.md`。


## 2026-08-26 1v1 一局决胜与三局两胜

- 1v1选角界面新增“一局决胜 / 三局两胜”赛制选择，默认保持一局决胜。
- 系列赛比分由与Phaser解耦的`BattleSession`维护；三局两胜任一方达到2胜才结束，平局不增加双方比分并继续下一局。
- 三局两胜在顶部HUD显示实时比分；中间局结束后停留1.2秒并自动开始下一局，不显示结算面板、不播放最终胜利音乐或胜者语音。
- 最终结算仅在系列赛分出胜负后显示，并展示最终比分；“再来一场”和重新选角都会从0:0开始。
- `npm ci`、22个测试文件/185项测试、ESLint和生产构建全部通过；安装审计仍报告既存17项依赖漏洞，构建仍提示主包超过500 kB。

## 2026-08-18 单人荒野决斗角色音量降低

- 新增单人荒野决斗角色音频统一缩放入口，普攻、技能、大招、命中/爆炸和角色胜利语音均按此前各自音量的50%播放。
- 普通战斗音效由55%降为27.5%，普里莫流星爆炸及格斯/莫提斯胜利语音由80%降为40%。
- 仅修改单人荒野决斗；1v1角色声音、背景音乐、胜利音乐与失败结算音均保持不变。
- 同步莫提斯专项测试到工程当前已有的3000普攻伤害与3000 ms长冲刺充能配置，未改动角色配置。
- `npm ci`、21个测试文件/180项测试、ESLint和生产构建全部通过；未启动常驻开发服务器。安装审计仍报告既存17项依赖漏洞，构建仍提示主包超过500 kB。

## 2026-08-09 主界面全局伤害倍率滑杆

- 模式选择主界面新增水平滑杆，范围0%–200%，右侧实时显示整数百分比；默认继续使用原有1/3倍率并显示33%。
- 新增持久的`GameSettings`，两种模式的会话在创建新对局配置时写入当前`damageMultiplier`；切换模式、重选角色和再来一局不会丢失设置。
- `CombatSystem`仍是唯一伤害缩放入口，现改为读取对局倍率并限制在0–2；治疗、移速、技能充能基础值和其他机制未被滑杆直接缩放。
- 新增5项专项回归，覆盖范围取整/钳制、双模式配置传递、0%/200%伤害边界、BattleManager实际应用及主界面滑杆接入。
- `npm ci`、21个测试文件/179项测试、ESLint和生产构建全部通过；未启动常驻开发服务器。安装审计仍报告既存17项依赖漏洞。

## 2026-08-09 莫提斯普通状态禁止冲刺后自动索敌

- 原因确认：`BattleManager` 的莫提斯专属转向在220 ms重定位窗口结束后仍会每帧读取最近敌人坐标并改写速度方向，因此未开启妙具也会主动追敌。
- 专属转向现已收紧为仅在妙具仍生效时运行；普通状态冲刺结束后始终保持冲刺方向，之后只允许碰撞、资源导航或明确特殊技能改变方向。
- 回归测试覆盖重定位窗口结束后的反向敌人场景，并确认妙具生效时仍可追击。
- `npm ci`、21个测试文件/174项测试、ESLint与生产构建全部通过；未启动常驻开发服务器。

## 2026-08-09 P5E 莫提斯完整机制

- 新增莫提斯：8000生命、285基础移速（427.5实际）、2000基础伤害、2000 ms基础冷却；角色半径67.5、直径135，普通/强化冲刺分别为202.5/405。
- 普攻采用角色圆沿每帧冲刺段形成的连续胶囊扫掠，一次可命中多个目标且每个目标只结算一次；敌人和箱子不阻挡冲刺，当前地图/动态缩圈边界会立即截停。
- 新增长冲刺连续充能条：5000 ms线性充满，任意普通攻击清零；强化冲刺只在冲刺期间获得35%减伤，使用格斯护盾式圆环但改为金色，没有护盾生命值。
- 新增蝙蝠群大招：202.5×337.5的移动有向矩形、855速度、1200最大距离、1800基础伤害；单次穿透多目标且各目标一次，英雄本体按实际生命伤害100%吸血，箱子与迪克头不吸血。
- 新增五秒攻速妙具，攻击冷却由基础值乘0.5计算；仅妙具期间允许朝敌人持续追击，普通状态冲刺后保持冲刺方向且不自动索敌。220 ms仅作为单人荒野决斗中恢复箱子资源导航前的前进缓冲。能量块/箱子继续优先于普通移动目标，拾取能量块时只有敌人与能量块方向相差不超过30°才允许冲刺攻击。
- 接入用户提供的普攻、大招、胜利音频，以及生成的八只完整蓝色蝙蝠群透明资产；莫提斯已加入两个选角界面和两个战斗场景。
- 新增15项P5E专项回归；全量21个测试文件/174项测试、ESLint和生产构建通过。浏览器短时预览因Windows环境中同时存在`Path/PATH`导致后台启动器即时失败，未留下监听进程。

## 2026-08-09 莫提斯小球图片资产

- 依据用户提供的莫提斯模型与头像，新增同现有角色一致的紧凑圆球造型：保留高礼帽、紫色脸、黄眼、尖鼻笑容、立领披风、蝴蝶结与铁铲特征，不包含腿部或普通人形比例。
- 最终资产为 `1254 × 1254` RGBA PNG，四角 alpha 均为 0，主体完整且未裁切；仅新增图片资产，未接入角色配置或修改战斗代码。
- 完成干净依赖安装、20个测试文件/159项测试、ESLint与生产构建验证。

## 2026-07-31 禁止普通角色自动索敌移动

- 已移除箱子AI中新增的朝敌人转向。敌人进入普通攻击范围时只解除箱子站桩；角色以停止前保存的方向恢复满速移动，不读取敌人坐标决定方向。
- 每名角色保存最后一个非零方向，碰撞、特殊技能或既有资源导航改变方向后会自然更新该记录。无历史方向的异常零速度状态仅使用种子化兜底方向，避免永久站立。
- 新增反索敌断言：原移动方向向上、敌人在右侧时，恢复后必须继续向上。全量159项测试、ESLint和生产构建通过。

## 2026-07-31 箱子附近AI移动与近战多段表现修复

- 箱子移动控制现在每帧先检查普通攻击范围内的存活敌人：有敌人时暂停箱子站桩逻辑并按停止前方向恢复满速移动；周围没有敌人且已到箱子攻击位置时才允许停下攻击箱子。
- 角色在没有有效能量块/箱子目标且速度意外归零时，会通过种子随机恢复一个满速方向，避免无目标情况下永久站立；行为继续可复现。
- 艾德加打箱子改为按原100 ms间隔依次结算两段围巾；普里莫按原80 ms间隔依次结算四段拳风。每段在触发时重新检查攻击者、箱子和距离，箱子提前摧毁或角色离开范围后不会产生幽灵命中。
- 新增2项AI回归并强化近战时间轴断言；当前20个测试文件、159项测试、ESLint和生产构建全部通过。

## 2026-07-31 迪克头部移动速度调整

- 迪克大招头部实际移动速度由 `427.5 px/s` 调整为原来的 `2/3`，即 `285 px/s`。
- 新增角色配置 `tickHeadMoveSpeedMultiplier = 2 / 3`；头部运行时基础速度与初始速度向量统一从该配置生成，没有修改艾德加或迪克本体速度。
- 迪克专项13项及全量157项测试、ESLint和生产构建全部通过。

## 2026-07-31 箱子攻击动画与迪克头部血条

- 艾德加和普里莫攻击能量箱时现在会发出与攻击角色相同的围巾/拳风表现事件，并以箱子坐标决定动画朝向；没有给箱子额外添加闪光或独立受击特效。
- 雪莉、斯派克、迪克和格斯攻击箱子继续复用原有弹丸或投掷物表现，战斗伤害、攻速、音效和箱子机制未修改。
- 十人单人荒野决斗中的迪克大招头部新增实时血条，显示当前生命/最大生命比例；1v1原有头部血条同步改为读取运行时最大生命。
- 新增2项回归并扩充既有表现断言；当前20个测试文件、157项测试、ESLint和生产构建全部通过。

## 2026-07-31 单人荒野决斗敌人攻击优先与伤害榜

- AI已经在攻击决策层覆盖箱子目标：普通攻击范围内存在合法敌人（含可优先攻击的迪克头部）时先攻击敌人；范围内没有敌人时才继续攻击已锁定箱子。移动目标保持不变，因此角色仍可向箱子移动并应对近身敌人。
- 新增与场景解耦的 `ShowdownDamageStatsSystem`。仅累计角色对敌方战斗单位实际造成的生命伤害与护盾吸收，按实际值计入并排除箱子伤害。
- 结算后在原结果卡片上方显示十人横向柱状伤害榜，按总伤害从高到低排列，显示角色名与整数伤害；重复英雄按选角槽位稳定显示为“名字1、名字2……” 。
- 新增3项专项回归；当前20个测试文件、155项测试、ESLint和生产构建全部通过。

## 2026-07-31 单人荒野决斗头顶能量显示放大

- 角色头顶能量块图标由 `36 px` 放大为 `72 px`，数量文字由 `20 px` 放大为 `40 px`，文字描边由 `4 px` 同步放大为 `8 px`。
- 图标与文字的横向间距按两倍尺寸同步调整，并将整组中心上移 `18 px`，保持与角色头部原有间隙，避免放大后覆盖角色。
- 尺寸、描边和偏移统一收口到 `SHOWDOWN_POWER_CONFIG`；152 项测试、ESLint 和生产构建通过。

## 2026-07-31 P5D 单人荒野决斗地图、能量箱与能量块

- 仅单人荒野决斗扩展为 `3840 × 2160` 逻辑画布与 `3600 × 1860` 竞技场，边界为 `120/3720/150/2010`，中心为 `(1920,1080)`；1v1 的 `1080 × 1920` 画布和竞技场保持不变。
- 十个出生点按 1.5 倍同步调整并继续使用种子化洗牌。缩圈仍从开局立即按实际时间线性进行，45 秒为 `1020/2820/615/1545`，90 秒收缩至中心且不造成伤害。
- 每局种子化生成 15 个 3000 生命能量箱。箱子显示 `150 px`、碰撞半径 `65 px`、箱间最小中心距 `225 px`、出生点最小距离 `375 px`、边界安全距离 `40 px`；每箱最多随机尝试 120 次，失败后使用固定网格补足。
- 箱子被合法伤害摧毁后只掉落 1 个能量块；角色死亡固定掉落 1 个。缩圈移除箱子或能量块时不掉落、不爆炸、不结算角色效果。
- 能量块世界显示 `112.5 px`、拾取半径 `45 px`。每块按基础值线性增加 10% 攻击和最大生命，并同步增加基础最大生命的 10% 当前生命；无上限、不复利、不增加治疗/护盾。
- 伤害倍率集中在 `CombatSystem` 的攻击者倍率入口，覆盖普通攻击、大招、妙具、持续伤害、分裂弹、地雷和召唤物；箱子走独立中立伤害通路，因此不触发格斯充能、艾德加吸血、超能充能、状态、击退或排名。
- AI移动目标与攻击目标拆分：`720 px` 内优先锁定最近能量块，之后检查 `960 px` 内箱子，每 `200 ms` 扫描一次并以 `1.25×` 距离作为锁定释放阈值。追能量块时仍攻击最近敌人；追箱子时攻击该箱。
- 两张用户图片通过图片编辑技能生成纯色键控版本并本地去背，最终透明素材位于 `public/assets/showdown/`。世界箱子/能量块和每个运行时角色独立的半透明头顶图标均已接入。
- `npm ci`、19 个文件/152 项测试、ESLint、TypeScript 与Vite生产构建通过。Vite仅报告现有单包超过500 kB警告；`npm ci`报告12项高危依赖审计告警。
- 浏览器人工验收未执行：两种安全后台启动方式分别因Windows `Path/PATH`冲突和10秒超时失败，4174端口确认未留下监听；遵循用户拒绝卡住操作的要求，未继续第三次启动尝试。

## 2026-07-28 格斯弹丸碰撞与贴图尺寸同步

- 格斯普通/满充能弹丸碰撞半径确认为 `35 px`；修正了磁盘配置中误存的 `100 px`。
- 两种模式的格斯弹丸贴图现在直接按弹丸实时碰撞半径缩放，保持原图片宽高比例：半径 35 时，1v1 为 `96 × 168 px`，十人模式为 `84 × 148 px`。
- 后续只需修改 `src/data/characters.ts` 中格斯的 `projectileRadius`，两种场景的贴图尺寸会自动等比例跟随，无需重复填写显示宽高。
- 本任务 2 项专项回归、ESLint 与生产构建通过。全量 132 项测试中 129 项通过；3 项既有 P5C 测试仍写死治疗 1600/护盾 5200，与当前用户手动配置的治疗 1000/护盾 2000 不一致，本轮未越权回退这些平衡数值。

## 2026-07-28 格斯实时护盾数值

- 1v1 与十人模式均在格斯世界血条右侧显示括号包围的实时整数护盾量，例如 `(5200)`、`(3174)`、`(0)`。
- 文本直接读取战斗核心的 `getGusShieldAmount(runtimeId)`，按格斯运行时实例更新；其他英雄不创建或显示护盾数值。
- 格斯死亡时文本同步隐藏，场景关闭时显式销毁；未改变护盾、伤害或 AI 数值。

## 2026-07-28 全局伤害与生命值整数化

- 实际伤害继续在 `CombatSystem` 应用全局倍率后统一使用 `Math.round`。
- `Fighter` 的初始生命、治疗量、治疗后生命和受伤前生命基准统一四舍五入为整数，生命偷取、比例治疗和外部写入的小数生命不会再传递到 HUD 或后续结算。
- 格斯独立护盾的线性衰减结果也按每次模拟步四舍五入，确保护盾吸收量、溢出生命伤害和浮动伤害数字均为整数。
- 新增 1 项整数化回归；完整测试为 18 个文件、132 项，全部通过。
- 本轮 `npm ci` 被两个外部 Node 进程持有的 esbuild/Rollup 二进制文件锁阻塞；未结束用户进程，改用 `npm install` 成功恢复依赖，随后测试、ESLint 与生产构建均通过。

## 2026-07-28 P5C 格斯完整机制

- 新增格斯（`gus`）：6600 生命、220 基础移速、780 普攻距离、2160 基础伤害；预判系数每发由 `SeededRandom` 独立生成于 `[0, 0.5)`，预测点限制在实时边界内。
- 普攻前三次合法命中分别填充三格鬼魂充能，第四次合法命中在真实弹丸接触点生成所属鬼魂；强化弹打空、撞边界或到达射程不会消耗满充能。
- 鬼魂以运行时角色 ID 严格归属，可多枚并存；所属格斯拾取治疗 1600，敌人踩中时仅在妙具准备好后引爆该格斯全部鬼魂，每枚独立造成 2160 基础范围伤害。
- 大招仅在 200 px 内存在活敌人，或 320 px 近距/500 ms 碰撞窗口内存在逼近的合法敌方伤害弹丸时释放。释放获得 5200 独立护盾，5 秒按绝对战斗时间线性衰减，并对 200 px 内敌人执行 130 px 无伤害击退。
- 护盾伤害在统一伤害入口优先吸收；当前护盾大于 0 时格斯普攻和鬼魂爆炸基础伤害乘 1.25，再统一乘全局 `1/3` 伤害倍率。
- 两种对局模式均接入格斯本体、蓝色普通气球、同轮廓黄色满充能气球、鬼魂和四个用户音频。血条上方显示无数字三格充能条：空格透明、部分黄色、满三格红色。
- 新增 16 项 P5C 回归测试；加入全局整数化回归后完整自动测试为 18 个文件、132 项，全部通过。ESLint 与生产构建通过；浏览器实机复核按用户“拒绝一切可能卡住的问题”的要求未启动常驻服务器。

## 2026-07-28 格斯基础小球资产

- 参照现有雪莉、艾德加与普里莫小球资产的圆润全身造型、粗黑轮廓和高饱和赛璐璐明暗，生成格斯基础小球图。
- 格斯本体采用浅金发、青蓝上衣与棕色短裤；按最新要求完全移除双脚、鞋子和腿部碎片，短裤下缘闭合为连续圆球轮廓。招牌蓝色气球作为肩侧独立配件，不再把气球误作角色身体或头像边框。
- 成品为 `1254 × 1254`、`Format32bppArgb` 透明 PNG，四角 Alpha 均为 0，保存于 `public/assets/characters/gus/gus-ball-transparent.png`。
- 本轮仅交付图片资产，尚未新增格斯角色配置或修改场景代码。
- 干净依赖安装、115 项自动测试、ESLint 与生产构建均通过。

## 2026-07-28 全英雄攻击特效一致性修复

- 已确认艾德加缺少攻击特效的直接原因：十人荒野决斗场景只播放拳击音效，没有加载围巾拳击贴图，也没有消费对应的表现事件。
- 艾德加两段普攻现在分别发出包含 `attackerId`、`targetId` 与 `hitIndex` 的表现事件；1v1 与十人模式均按真实攻击者和目标播放左右围巾特效，同英雄镜像或多人重复选择时不会串位。
- 普里莫四段拳风同样按攻击者分别管理；十人模式不再丢弃拳风事件。
- 十人模式补齐艾德加妙具围巾、普里莫陨石预警、斯派克大招飞行小球，并同步雪莉冲刺缩放和普里莫跳跃高度。
- 雪莉弹丸/大招、斯派克母弹/分裂弹/妙具/大招、迪克手雷/地雷/护盾/头部/爆炸的既有表现路径已逐项静态复核，未发现新的断路。
- 新增 4 项回归测试，当前为 17 个测试文件、115 项测试全部通过；干净依赖安装、ESLint 与生产构建通过。
- 按用户要求，本轮不再启动任何常驻开发服务器或端口轮询；浏览器画面人工复核未执行，避免再次出现终端长期等待。

## 2026-07-28 P5B mode selection and ten-fighter solo showdown

- The game now starts on an explicit mode picker. Entering or leaving a mode destroys the current Phaser instance and creates a new one, preserving the existing 1080 × 1920 portrait 1v1 canvas while giving solo showdown an independent 2560 × 1440 landscape canvas.
- Added a two-row P1–P10 hero picker. Every slot may independently select any current hero, duplicate heroes are valid, P1 is always the main observed fighter, and all ten runtime IDs remain unique.
- Added a seeded ten-fighter free-for-all with shuffled legal spawn assignments, nearest-enemy targeting, existing in-range Tick-head priority, P1 spectating after elimination, and locked placements 10 through 1.
- Added a time-based rectangular hard-boundary shrink from `(80,100)–(2480,1340)` to `(1280,720)` over exactly 90 seconds. Fighters, jumps, projectiles, Tick objects, Spike fields, and Meteor landing positions consume the live boundary; the shrink itself deals no damage and remains stable when the legal region is smaller than a fighter.
- Added the generated 2400 × 1240 light-green checkerboard arena background. It follows the current small-map style and preserves the centered translucent `@荒野小球对战` watermark.
- P1 placements 1–5 use the existing victory music; placements 6–10 use the new local failure cue. Result audio starts only when the whole match ends.
- Visual browser verification passed for the mode picker, ten-slot picker, landscape match, watermark, P1 marker, shrinking boundary/mask, and portrait 1v1 regression with no console errors.
- Final automated verification: clean install, 16 test files / 111 tests, ESLint, and production build pass.

## 2026-07-27 Tick head durability and grenade prediction

- Increased Tick's independently damageable Super head from 1500 to 2000 HP.
- Tick's normal throw projects the target's current velocity by 60% of the 500 ms grenade flight time, producing a 300 ms linear lead instead of always targeting the enemy's current position.
- The lead ratio is character configuration, clamped to 0–1 at runtime; stationary targets retain the previous landing point and predicted points still respect the mine-safe arena margin.
- Added regression coverage for the 2000-HP head and moving-target landing prediction.
- Final verification: clean dependency installation, 15 test files / 98 tests, ESLint, and the production TypeScript/Vite build all pass.

## 2026-07-27 Tick mine edge-contact damage fix

- Fixed a mismatch between Tick mine triggering and explosion damage: contact used the fighter and mine collision circles, while damage incorrectly required the fighter centre to be inside the 75 px blast radius.
- Tick mine damage now resolves when the 75 px explosion circle intersects the target fighter's collision circle. Edge contact therefore damages reliably without hard-coding a guaranteed hit count or changing the configured damage/radius.
- Added an 88 px centre-distance regression: exactly one contacted mine explodes, deals 453 effective damage, and leaves the other two mines active.
- Final verification: 15 test files / 97 tests, ESLint, and the production TypeScript/Vite build all pass.

## 2026-07-25 Hidden per-round battle seeds

- Removed the bottom-of-arena seed label from the player-facing battle scene.
- `BattleSession` now creates a distinct seed for each new BattleScene configuration, including restarts, while retaining the seed internally for that individual simulation.

## 2026-07-25 Approved low-white Spike Super asset

- Switched the active Spike Super field texture to the user-approved `spike-super-field-low-white.png`; white ground mist and central white flash are transparent/faint while blue spikes and the cyan ring remain. No combat values or behavior changed.

## 2026-07-25 Spike Super ground-layer correction

- Lowered the active Spike Super field artwork to ground depth 3, below fighter bodies (depth 5), combat projectiles, HP bars, floating values, and HUD. The field remains visible over the arena but cannot cover combat objects.

## 2026-07-25 Spike feedback readability and throw path

- Same-frame combat floats are now merged by target and damage/heal type, so simultaneous independent split hits show one readable total (for example `-1080`) without changing the three underlying damage resolutions.
- Reduced Spike Gadget activation range from 450 px to 225 px.
- Added a subtle 500 ms Spike Super throw line and small flying parent-ball visual from caster to locked landing point before the supplied Super field appears.

## 2026-07-25 Spike split-contact and Gadget cleanup

- Removed the extra one-shot Gadget fan overlay; the five real Gadget projectile objects now render the supplied cropped golden needle only.
- A parent-hit split now translates its common origin from the parent-radius contact surface to the child-spike contact surface. The forward, forward-left, and forward-right projectiles can therefore independently enter the target's collision circle from a true contact-side explosion; no fixed multi-hit damage is applied.
- Added a regression test proving at least two independently simulated child spikes can collide after a direct parent hit.

## 2026-07-25 Spike visual correction

- Corrected Spike's visible split projectiles by cropping the supplied single-needle source from the six-direction reference, so all six independently moving child bullets use the supplied art rather than a tiny full-sheet thumbnail.
- The Gadget now plays the supplied five-needle fan artwork at release; the Super now renders the supplied circular field artwork for its active duration. Their combat collision objects remain independent.
- Increased only Spike normal-attack cooldown slightly, from `1000 ms` to `1100 ms`.

## 2026-07-25 Spike P4A integration

- Added Spike (`6000` HP, base speed `220`, actual speed `330`) to selection and mirror-safe runtime identities.
- Integrated supplied Spike art and audio: normal shots use `spike_atk_01.ogg`; splitting and Super arrival use `spike_ulti_explo_01.ogg`; Gadget has no sound.
- Selection is a compact two-column grid of small hero-ball portraits with no detailed stat cards.

## 2026-07-23 Edgar striped-scarf normal-attack visuals

- Replaced the flat purple Graphics lines with two project-local transparent PNG effects: a curved upper scarf for the first hit and a curved lower scarf for the second.
- Each asset contains only a purple-and-white striped scarf, violet motion trail, and small impact spark; neither contains an Edgar body.
- `EdgarAttackVisualSystem` still reuses only two effect objects and calculates their rotation from Edgar to the live target at each existing attack beat. Combat numbers and timing are unchanged.

## 2026-07-23 Edgar normal-attack ghosting fix

- Removed the full-character attack-montage texture and all per-hit Edgar image creation from the normal-attack presentation path.
- Added `EdgarAttackVisualSystem`, which pre-creates exactly two reusable Phaser Graphics scarf effects. The first and second existing punch beats independently use the left and right effect behind the one existing Edgar ball, then each effect resets and hides after 155 ms.
- The normal-attack configuration remains unchanged: Shelly 1000 ms cooldown; Edgar 500 ms sequence cooldown, 100 ms hit interval, 170 px range, 360 actual damage per hit, and 35% lifesteal.

## 2026-07-23 Edgar normal-attack artwork effect

- Superseded by the ghosting fix above: the full-character montage is no longer kept or loaded at runtime.

## 2026-07-23 Result overlay layering and pure-black HP values

- Set the result overlay container to scene depth 100, above fighter artwork, projectiles, and HUD graphics so the winner panel cannot be covered by a battle ball.
- Removed the light outline from world-anchored HP values; they now render as pure black text.

## 2026-07-23 Compact top HUD and Shelly attack cadence

- Consolidated the top HUD into a dark information card and moved ability labels and bars upward, removing the empty space left by relocating health bars to the fighters.
- Fighter-world HP values remain below their balls and now use black text with a light outline for grass-background contrast.
- Shelly normal-attack cooldown is now 1000 ms. No other combat statistic changed.

## 2026-07-23 Hero voice, ability audio, and fighter health bars

- Added the seven user-supplied OGG files as Shelly/Edgar normal-attack, super, and victory voice audio.
- Each Edgar attack sequence emits its two punch sounds at the two combat beats; Shelly and Edgar supers emit their corresponding super sounds; the victor's lead voice plays with the victory result.
- Health bars and HP values now follow their fighter and render below the ball; names and charge HUD remain at the top.

## 2026-07-22 Shelly super slow removal

- Removed slow parameters from Shelly's super configuration and projectile creation.
- Super pellets retain their existing damage, range, spread, speed, and charge behavior, but no longer add a status effect to the target.

## 2026-07-22 Fixed side spawns

- The rectangle arena now supplies fixed left/right spawn coordinates: Shelly at `(180, 1010)` and Edgar at `(900, 1010)`.
- Each battle seed still independently selects the fighters' initial movement directions. The 720 px starting gap is beyond Shelly's 486 px normal-attack range.

## 2026-07-22 Melee attack sound reliability

- Edgar's existing `melee` combat cue now plays through a pre-created dedicated Phaser sound instance rather than a one-shot manager lookup.
- The audible melee level is raised to `0.9`; gun attacks remain separate at `0.5`, and each attack sequence still emits one shared cue.

## 2026-07-22 Combat floating-number readability

- Damage is now emitted as an explicit combat event and displayed in red.
- Edgar normal-attack lifesteal and Shelly's one-time passive each emit their actual restored health as an independent green floating number.
- This presentation path preserves simultaneous damage and healing instead of inferring either from net health changes.

## 2026-07-22 Shared attack sound effects

- Added original project-local gun and melee WAV effects.
- Shelly normal and super shots emit one shared gun cue per attack action; Edgar's two-hit normal attack emits one shared melee cue per attack action.
- BattleManager exposes consumable audio cues and BattleScene plays them, keeping sound output out of damage calculation. 67 tests pass.

## 2026-07-22 Edgar jump visual/physics landing synchronization

- Fixed the mismatch between Edgar's final jump-animation position and his subsequent landing position.
- The close-to-target landing point is now updated on the active jump before `JumpSystem` interpolation each simulation substep. Landing animation, fighter coordinates, and landing damage therefore use one shared point; no post-landing coordinate correction remains.
- Added regression assertions that landed fighter coordinates equal `jump.landingX/Y`. Tests, lint, and production build pass.

## 2026-07-22 Arena music and Edgar close-landing update

- Replaced the active arena background with the newly user-provided light-green image.
- Added user-provided battle music (looping during a battle) and victory music (starts after a result, stops after 6000 ms). Scene shutdown stops and disposes both sounds and its pending timer.
- Edgar super and successful scarf-gadget jumps now perform a collision-safe post-landing placement 112 px from the live target, within his 170 px normal-attack range and outside the 108 px fighter-overlap distance.
- Regression suite: 66 passing tests in 11 files; lint and production build pass.

## 2026-07-22 Transparent fighter art and HUD readability fix

- Generated project-local 32-bit ARGB fighter textures from the user-supplied RGB artwork. White/grey checkerboard pixels connected to the source image edge are transparent; enclosed white clothing and highlights remain opaque.
- Replaced scene texture loading with the transparent variants and removed the runtime geometric image-mask workaround.
- HUD health bars, charge labels, and charge bars now use separate vertical rows; HUD text has a higher display depth than its graphics, preventing the observed covered characters.
- Added a regression test for transparent asset use and HUD layering. Current test total: 64 passing tests in 11 files.

## 2026-07-22 Asset integration and Edgar landing follow-up

- Added user-provided Shelly, Edgar, scarf, and arena artwork under `public/assets/` and loaded them in `BattleScene`.
- Fighter artwork is circularly masked to keep the supplied square RGB source backgrounds out of the battle view; the arena texture is stretched only inside the logical arena.
- Edgar's super jump and a successful scarf-gadget jump now inherit the living target's direction at the exact landing step, while retaining Edgar's own current speed. A stationary target keeps the original jump direction.
- Regression suite: 63 tests in 11 files pass; lint and production build pass. No stats, ranges, cooldowns, or damage values changed.

更新时间：2026-07-22  
当前版本：`0.1.0`  
当前阶段：P2E 居中、跳跃免疫与埃德加近战修复  
总体状态：P2E IMPLEMENTATION PASS — 浏览器人工验收待本地可访问环境确认

## 已完成

- 修正 HUD 中埃德加的显示名为“艾德加”；雪莉普通弹在攻击范围外增加一个子弹直径（506 px）后销毁；埃德加围巾妙具新增可视化延伸/端点反馈。

- P2E：移除 Phaser `CENTER_BOTH` 与 CSS flex 的双重定位，改为 CSS 全视口 grid 居中与 Phaser `FIT` / `NO_CENTER`。
- P2E：增加 `Fighter.isAirborne`，仅真实 JumpSystem 飞行阶段免疫弹丸；围巾延伸阶段仍可受击，落地恢复阶段不再免疫。
- P2E：埃德加普通攻击序列冷却由 750 ms 调整为 500 ms，保持 170 射程、双段 360 实际伤害与 35% 吸血不变。

- P2D：Phaser 使用 `FIT` / `CENTER_BOTH` 挂载到真实的 `#game-container`；页面根容器全屏 flex 居中并隐藏溢出。
- P2D：统一伤害入口按 `GLOBAL_DAMAGE_MULTIPLIER = 1 / 3` 与 `Math.round` 结算；普通攻击大招充能显式保留基础伤害贡献。
- P2D：雪莉、埃德加妙具分别在 8 秒、10 秒充满；本轮没有修改生命、移速、射程、冷却或技能机制。

- 修复埃德加围巾妙具：动作状态系统允许从 `moving` 进入 `tethering`，围巾命中后会先结束围巾状态再进入跳跃，避免状态机阻止妙具生效。

- 项目方向已确定：1V1 AI 自动对战，用于生成或录制短视频。
- 玩家不操作角色，双方完全由 AI 控制。
- 已确定首版技术栈、目录结构和阶段范围。
- 已建立 GPT–Codex 协作文档。
- 已建立 P0/P1/P2 任务顺序和验收标准。
- 已在当前唯一工作目录创建 Phaser 3 + TypeScript + Vite 工程基线。
- 已配置 TypeScript strict、ESLint、Vitest 和 `.gitignore`。
- 已建立按设计分层的基础模块、三种 Scene、配置类型与静态占位战斗场景。
- 已实现可注入种子的 `SeededRandom` 及其基础单元测试。
- 已实际通过 `npm ci`、`npm test`、`npm run lint` 与 `npm run build`。
- 已实现种子化出生、直线匀速运动、矩形墙体反弹和圆形角色弹性碰撞。
- 已实现接触/邻近/远程攻击判断、直线子弹、统一伤害、死亡、胜负与重新开始。
- 已以几何占位图显示实时生命值、运动方向、子弹与结算按钮。
- 已替换为雪莉与埃德加，并实现 1.5 倍初始化移速、固定子步进与高速碰撞稳定性。
- 已实现雪莉五发扇形普通攻击、埃德加两段普通攻击、生命偷取及雪莉单局低血量被动。
- 已实现大招与妙具独立充能框架、伤害来源和 HUD 充能条；本轮不可释放。
- 已实现统一动作状态、雪莉冲刺妙具、九发超级霰弹与可刷新减速状态。
- 已实现埃德加锁定落点的 500 ms 抛物线跳跃、直接/范围落地伤害与恢复锁定。

## 未完成

- 当前环境未提供 `git` 可执行命令，无法完成 Git 初始化；需在具备 Git 的环境中执行 `git init`。
- 埃德加大招、跳跃、妙具、拉拽及 P2C 仍未开始。

## 当前唯一授权任务

P5B 模式选择、十人单人荒野决斗与 90 秒缩圈已完成；等待下一项用户授权。

## 风险

- 过早加入大量角色会导致技能架构失控。
- AI 若直接堆积在 Scene.update 中，后续很难测试和扩展。
- 使用多个工程副本会造成 GPT、Codex 和本地代码状态不一致。
- 正式素材比例不统一可能导致碰撞体与显示层耦合。

## 下一状态目标

解决 Git 工具缺失后，复核唯一工程项；下一阶段仅在收到明确授权后再开始。

```text
GIT BASELINE PASS
```
## P3A — 2026-07-24

- Added Primo, his approved ball art and four supplied audio clips, plus character selection before each battle.
- Battle runtime now assigns unique instance IDs (`left-primo`, `right-primo`, etc.), allowing mirror matches without shared combat state.
- Added Primo's four-hit normal attack, Meteor gadget warning/impact, variable-distance jump, landing burn, and cleanup on result.
- Follow-up: Meteor and jump landing radius are now 247 (1.3×); Meteor has a lightweight falling ember/impact animation and burn has a muted red target glow.
- Follow-up: added a transparent user-referenced Primo punch-wind asset and four directional, non-overlapping reusable punch effects; Meteor now destroys its falling object at the exact landing point and uses a separate synthesized explosion sound.
- Follow-up: Meteor radius is 210 px. The explosion is now a packaged WAV asset rather than browser-only synthesis; Primo punch wind uses explicit on-screen dimensions. Shelly normal/Super spreads are reduced 15% (28→23.8°, 42→35.7°).
- Follow-up: Primo punch-wind cross-width now expands to 54 px, matching the fighter collision radius.
- Follow-up: cropped transparent padding from the punch-wind source and changed its texture key to `primo-punch-wind-v2`, ensuring the visibly wider 64 px effect loads instead of a browser-cached padded version.
- Follow-up: Primo Meteor now uses the first 1.019 seconds of the user-supplied explosion MP3.
- Follow-up: removed the pink/purple central beam and its pointed front from the active Primo punch-wind texture (`v5`).
## Windows launcher — 2026-07-24

- Added hidden VBS launcher, PID-managed start/stop batch files, desktop shortcut script, and dedicated launcher/Vite logs.
- Verified the launcher starts Vite on `127.0.0.1:5173`, writes `.tmp\vite.pid`, and the stop script closes only that recorded process tree.

## 2026-07-25 P4B portrait arena reduction

- Centralized the sole runtime arena as `SHORT_VIDEO_ARENA`: `left=90`, `right=990`, `top=250`, `bottom=1600` (900 × 1350, center 540/925).
- Fixed mirror-safe spawns are `(315,925)` and `(765,925)`; background/border derive from the same bounds and result controls are in the `y=1600–1920` safe zone.
- Canvas remains 1080 × 1920 with Phaser FIT/CENTER_BOTH. No hero statistics, skills, collision radii, art, or AI changed.

## 2026-07-25 25% fighter-size synchronization

- All four fighter collision radii are now `67.5` (from `54`, exactly 1.25×), and their in-battle sprites, hit reaction, dash pose, shadow, health anchors, and status halos use the matching visual scale.
- Scaled body-bound ability presentation/collision sizes: Shelly pellet radius `10 → 12.5`; Spike parent/split radii `18 → 22.5` and `8 → 10`; Edgar tether width `22 → 27.5`; Edgar/Primo jump visual heights and Edgar/Primo attack visuals are 1.25×.
- Deliberately unchanged independent area-effect radii: Edgar landing damage, Primo Meteor/landing damage, and Spike Super field. Damage, cooldowns, ranges, speeds, AI, and supplied assets remain unchanged.

## 2026-07-26 Hero asset directory normalization

- Moved Shelly, Edgar, and Primo's active images and audio into `public/assets/characters/<hero-id>/`, matching Spike's directory level.
- Scenes now load every hero asset from its character directory; only arena art and shared music remain under `public/assets/`.
- Removed 19 unreferenced obsolete assets: old ball art, transparency intermediates, superseded Primo punch winds, legacy sounds, and inactive Spike source variants.

## 2026-07-27 P4C Tick

- Added Tick (`tick`) with 4800 HP, 220 base speed, 560 normal range, and the current 2000 ms attack cooldown.
- Tick's cluster grenade lands after 500 ms and creates three independent mines on a 90 px-radius equilateral triangle. Its current landing rule leads moving targets by 60% of flight time. Each mine has real contact detection, 2200 ms lifetime, 75 px explosion radius, and 1360 base damage.
- Tick's automatic gadget triggers at Edgar normal range +30 px (`200`), grants one second of 50% damage reduction, then deals 1360 base area damage and applies a 130 px one-shot knockback with the target's new direction facing away from Tick.
- Tick's Super creates one independently damageable 2000-HP head at Edgar's actual 427.5 px/s. It tracks the nearest enemy, explodes for 4000 base damage on contact, and does no explosion damage when killed.
- Enemies prioritize an opposing Tick head only while that head is inside their normal attack range. Tick uses the headless body texture only while a live head exists and restores automatically afterward.
- Added all supplied Tick images and audio under `public/assets/characters/tick/`; the edge-connected grey image backgrounds were removed without redrawing the supplied art.
- Character selection now supports five compact hero rows and uses each visible portrait circle as its actual click target.
- Spike split-spike travel distance changed from `190` to `237.5` (+25%) per the latest explicit requirement.
- Baseline before P4C: 14 test files / 86 tests, lint, and build passed. P4C regression coverage includes configuration, mines, shield/knockback, head lifecycle, contact explosion, and range-limited head priority.
- Final P4C verification before the mine-edge hotfix: 15 test files / 96 tests passed; ESLint and the production TypeScript/Vite build passed.
