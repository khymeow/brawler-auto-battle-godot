> 用户复核后的新授权：用户已明确回复“可以提交github了我检查完毕”。此前“P6仅本地、不再提交”的限制适用于审阅前阶段，现允许把已复核的P6版本追加提交至同一Private仓库main。原基线保留，不强推、不发布Release；保留本地原master与其他未提交工作。

# P6 当前状态：已完成本地美术整合与回归（2026-11-04）

- Private远程基线已成功备份并新裸拉取核验： https://github.com/khymeow/brawler-auto-battle-godot ，唯一提交692503617b4a385ce40025052d17aa180ac499ff，289个文件树逐项相同、fsck通过；原本地master/HEAD与Remote保留。
- [x] 原工程/资产审计与11张修改前GPU图；[x] 官方分类实际检索；[x] 两字体与单人荒野图标下载/导入/实际使用；[x] 原生地面/中央Logo/边界、世界HUD/箱子能量反馈、三模式选择/结算统一。
- [x] 11张同seed77修改后图；[x] Godot1271+299+244逻辑；[x] 649原生UI、43专项、92女枪/36训练检查、17UI/19技能画廊；[x] PCK构建/包内启动与三模式GPU运行；[x] 219原core/skills/data/assets哈希不变。
- [x] 两场景各600真实GPU采样，P6平均4.33/4.97ms，P95为5.39/7.79ms，均无超过16.67ms帧；本机60FPS有余量，不作全设备保证。
- 本轮首次字体无头导入曾原生异常退出，经实际图形导入后后续检查通过；一次测试工具热换渲染器卡住的采样已排除并独立进程重测。官方完整地面/战斗序列未匹配，依允许方案近似/沿用；主观美术/声音与极端拥挤世界姓名仍需体验，历史跨引擎差异未扩改。
- 完整A–F验收、来源与限制：BrawlerAutoBattleGodot/docs/P6_DELIVERY.md；全部前后对照：BrawlerAutoBattleGodot/evidence/p6-compare.html；本轮文件清单：BrawlerAutoBattleGodot/P6_CHANGES.txt。
- 阶段0以后无commit/push/sync/release，美术代码资源全在本地，原未提交工作保留；没有执行旧Web/npm或新建第二套游戏。下方“等待登录”为已解除历史记录。

# TODO.md

## P6官方风格还原

- [x] 审计真实Godot工程、Git状态和当前角色/模式/地图/箱子/能量/资源。
- [x] 保存11张修改前实机截图与可复用seed77场景脚本；Godot1271/299/244基线回归通过。
- [x] 准备279文件清单/哈希及本地安全归档，未覆盖原历史/Remote/未提交修改。
- [ ] 完成GitHub网页正常登录（当前必要外部条件）。
- [ ] 新Private仓库、一次基线提交/推送、远程可恢复验证；此项通过前不开始美术。
- [ ] 按P6完成官方目录实查、下载/清单、原版风格规范、地图/物品/HUD/必要技能/UI/结算、纹理/性能/回归、前后对比与最终报告；基线之后禁止任何提交/推送。

## 游戏视觉统一升级

- [x] 检查Godot三模式/现有素材/测试，保留原工作区；建立统一原生UI主题。
- [x] 原创大厅与UI图标实际接入、来源/提示词/哈希记录；按后续反馈恢复原地图亮度/中央Logo，撤回新草地。
- [x] 模式卡/滑杆、双方英雄网格、十人位置卡、训练队伍栏和路线已选提示。
- [x] 新HUD/边框/浮字描边、暂停/声音反馈、实际形态胜者、十人伤害榜、图标。
- [x] 648原生检查/16GPU图、各尺寸与三模式输入、23核心/配置文件未改、原逻辑/图形/安装/185测试/Lint/构建/PCK。
- [ ] 用户体验长时间观看、次要小字与听感；按反馈继续小范围优化，不额外消耗额度扩展玩法。

## 2026-10-28 觉醒女枪短间隔

- [x] 复用sniperReselectDelayMs，将三发之间重新预瞄等待设为300ms，保持首发和穿线规则。
- [x] 检查冷却前1ms/到期、三发最短间隔及等待期间普攻；299女枪/244训练/1271原对战/185旧测试、安装/Lint/构建通过。
- [ ] 用户体验0.3秒节奏；如需微调只改该配置值。

## 2026-10-28 训练模式

- [x] 检查原角色/阵营/伤害/选人/地图/生命周期与资源库，开发前实际搜索官方Fan Kit与媒体中心。
- [x] 独立模式配置、1–9路线多选、同队防友伤、唯一中央28000HP/220伤害静止国王塔。
- [x] 分散出生、大目标近战/跳跃、独立1500ms复活/新生命状态、旧对象清理、塔毁完成/重开。
- [x] 固定塔觉醒穿线与不重复触发、精英新生命5秒、合法炮台/召唤物阵营与不充能规则。
- [x] 官方三PNG实际接入国王塔/训练营选人展示/皇冠HUD，来源ID/哈希与GPU画面检查。
- [x] 244训练检查、36原生图形检查/15截图、12轮全员复活压力检查、正常模式与女枪回归、安装/185测试/Lint/构建/PCK运行。
- [ ] 本次官方库未找到独立塔战斗/摧毁序列，当前原创特效和几何残骸；获得后可替换assets/training/effects。
- [ ] 用户体验多角色拥挤场景、文字/声音与暂定塔射程/射速；既有历史跨引擎差异继续单独处理。

## 2026-10-28 火枪手双路线

- [x] 检查原工程、配置、AI/弹丸/召唤物/声音/胜利系统；保留旧七英雄数值。
- [x] 单火枪手选角入口与二级路线弹窗，双模式、普通开局、两路线独立。
- [x] 三次主战角色实际命中、固定移动预瞄连续外入判定、3发极快实体狙击与重复觉醒。
- [x] 5秒精英、合法前方部署、独立可击杀炮台、无时限、攻击/落地/死亡与重开清理。
- [x] 所有形态普攻基础伤害1800、小幅可复现随机预判；召唤物受击不充能、死亡不留灰影。
- [x] 三形态小球适配、官方炮台/三种静态表情、11项音效、来源与哈希、可扩展实际形态胜利配置。
- [x] 284专项断言、42+1完整对战、92原生图形检查/19截图，旧1271/185回归、17UI/19特效、PCK火枪手启动、安装/Lint/构建与文档。
- [ ] 完整原版动态表情、已确认的普通表情对应声音、炮台摧毁专用声音：本次未取得，按后备方案交付。
- [ ] 用户主观听感、动态读线与平衡体验；不为预设胜率改旧角色。

## 2026-10-28 Fan Kit官方素材接入

- [x] 记录用户已获官方授权、仅本地非商业且不上传的说明，解除上一轮授权等待。
- [x] 扩展战斗关键词与角色分类检索，区分图标、声音、胜负动画和真正战斗序列。
- [x] 下载8张官方PNG，建立ID/来源/哈希清单，接入七英雄HUD与短暂施放提示。
- [x] 19张GPU截图、真实妙具/透明/哈希/回收/状态隔离检查；Godot逻辑、PCK、旧安装/185测试/Lint/构建。
- [ ] Fan Kit本次未找到可直接使用的战斗特效序列，继续替换依赖后续可用资源。
- [ ] 用户主观体验图标提示和双模式可读性。

## 2026-10-28 Godot攻击、技能特效优化

- [x] 核查官方Fan Kit分类、搜索结果与素材使用政策，记录来源；没有新增官方资产。
- [x] 原创表现层增强七英雄攻击、命中、跳跃、冲刺、陨石、护盾、地雷和鬼魂效果。
- [x] 浮字避让、透明角色、特效回收/数量上限与重开清空。
- [x] 12张实际GPU截图及战斗/RNG不变检查，Godot1271断言、完整对局与PCK启动验证。
- [x] 离线安装、原185测试、Lint、构建和状态/来源/验收文档。
- [ ] 用户体验动态效果与密集十人战斗的可读性。
- [x] 用户随后说明已获官方授权，已按该说明继续检索并接入8张官方图标；战斗序列仍未找到。

## 2026-10-28 Godot七英雄与双模式迁移

- [x] 去除角色常驻实色圆底，显示透明图片。
- [x] 删除主动接敌变体，恢复原移动、资源导航、随机源与子步进。
- [x] 迁移七英雄完整技能、双边选角/镜像、赛制、倍率。
- [x] 迁移十人选角、缩圈、资源、成长、观战、名次与伤害榜。
- [x] 原图音接入、54项资源/7角色配置一致性检查。
- [x] Godot1271断言、59局完整对战、15张图形验收、包内双模式启动。
- [x] 旧安装、185测试、Lint、构建及文档更新、本地提交。
- [ ] 继续定位长时间跨引擎差异：当前49配对有3组最终胜者不同，不能标记完全等价。
- [ ] 用户主观听感/手感验收。
- [ ] 后续制作带模板的Windows独立EXE。

## 2026-10-27 Godot 重制第一阶段

- [x] A：核查旧项目、最新两英雄配置、核心系统、测试及资源。
- [x] B：独立Godot工程、基础角色、自动移动/索敌、普通攻击、碰撞与胜负。
- [x] C：雪莉完整技能、埃德加完整技能、共享跳跃与腾空子弹免疫。
- [x] D：逻辑测试、100局完整模拟、资源校验、真实窗口与图形验收、重开、PCK构建与启动。
- [x] 旧工程安装、185项回归、Lint和生产构建。
- [x] 中文运行说明、迁移对照、明确差异、修改清单和本地版本提交。
- [ ] 用户体验声音和战斗手感。
- [ ] 后续另行授权：主动接敌节奏、战斗浮字/特效优化、带模板的Windows独立包。

## 2026-09-11 美术与 UI 优化

- [x] 建立统一主题、卡片、头像、按钮与竞技场装饰组件。
- [x] 重做主菜单、英雄模式展示与伤害设置卡片。
- [x] 1v1整卡选角、出战预览、赛制选中反馈与十人选角布局。
- [x] 双模式HUD、1v1计时、满充提示及结算按钮统一。
- [x] 选角原地更新、滑杆拖动边界与场景事件/按钮动画清理。
- [x] 完成安装、185项回归、Lint、构建及横竖屏浏览器交互检查。


## 1v1 一局决胜与三局两胜

- [x] 在1v1选角界面增加两种赛制选择并默认一局决胜。
- [x] 在会话层维护三局两胜比分和先到2胜的完成条件。
- [x] 在战斗顶部显示三局两胜实时比分。
- [x] 中间局结束后自动进入下一局，系列赛未完成时不显示结算。
- [x] 最终结算展示最终比分，再来一场与重选均重置比分。
- [x] 覆盖单局、2:0、2:1、平局和重置流程并完成全量自动校验。
- [ ] 浏览器实际交互与画面复核。

## 单人荒野决斗角色音量降低

- [x] 将单人模式普攻、技能、大招、命中/爆炸与角色胜利语音集中到统一音量缩放入口。
- [x] 所有角色音效按原混音音量的50%播放。
- [x] 保持1v1、背景音乐及胜负结算音乐音量不变。
- [x] 新增音量缩放、场景隔离和异常输入回归。
- [x] 完成`npm ci`、全量180项测试、ESLint和生产构建。

## 主界面全局伤害倍率滑杆

- [x] 新增0%–200%水平滑杆及实时百分比显示。
- [x] 保留原有1/3默认倍率，并将用户设置持久保存在页面生命周期内。
- [x] 将倍率显式传入1v1和单人荒野决斗配置，再注入统一伤害入口。
- [x] 覆盖0%/200%边界、百分比钳制、双模式传递和界面接入测试。
- [x] 完成`npm ci`、全量179项测试、ESLint和生产构建。

## 莫提斯普通状态冲刺后错误索敌修复

- [x] 定位220 ms重定位结束后仍进入最近敌人转向分支的原因。
- [x] 将莫提斯敌人方向转向限制为仅妙具生效期间执行。
- [x] 增加普通状态越过重定位窗口仍保持冲刺方向、妙具期间才转向的回归测试。
- [x] 完成`npm ci`、全量174项测试、ESLint和生产构建。

## P5E 莫提斯完整机制

- [x] 写入莫提斯具体配置值，不使用角色ID运行时引用。
- [x] 实现胶囊扫掠、多目标单次伤害、穿过单位和边界截停。
- [x] 实现5000 ms连续充能、任意普攻清零、双倍距离和冲刺期间35%减伤。
- [x] 实现矩形穿透蝙蝠群、英雄实际伤害吸血、箱子/迪克头排除。
- [x] 实现五秒基础冷却×0.5妙具、普通状态禁止索敌和仅妙具期间激进追击；220 ms只作为箱子资源导航恢复缓冲。
- [x] 适配能量块、箱子、动态缩圈、多实例与死亡/重开清理。
- [x] 生成蓝色完整蝙蝠群透明资产并接入普攻/大招/胜利音频。
- [x] 在1v1与十人模式加入选角、连续充能条、金色减伤表现和蝙蝠群显示。
- [x] 新增15项P5E专项测试。
- [ ] 浏览器人工画面验收：后台预览启动被Windows重复`Path/PATH`环境键阻断；未启动常驻服务器。

## 莫提斯小球图片资产

- [x] 对照莫提斯模型、头像与现有角色小球资产生成紧凑圆球造型。
- [x] 保留高礼帽、紫色脸、黄眼、尖鼻笑容、立领披风、蝴蝶结与铁铲辨识特征。
- [x] 移除生成背景并验证四角透明、主体未裁切。
- [x] 完成159项测试、ESLint和生产构建。
- [ ] 待后续莫提斯机制需求明确后再接入角色配置与选角界面。

## 禁止普通角色自动索敌移动

- [x] 移除附近敌人的坐标导向逻辑。
- [x] 解除箱子站桩时恢复角色最后一个非零方向。
- [x] 增加“敌人在右侧但角色继续向上”反索敌回归。
- [x] 完成159项测试、ESLint和生产构建。

## 箱子附近AI移动与近战多段表现

- [x] 普通攻击范围内有敌人时停止箱子站桩并恢复移动。
- [x] 无有效资源目标且速度为零时以种子方向恢复移动。
- [x] 艾德加攻击箱子按100 ms前后播放两段围巾并逐段结算。
- [x] 普里莫攻击箱子按80 ms依次播放四段拳风并逐段结算。
- [x] 对延迟段增加存活、箱子存在和攻击距离复核。
- [x] 完成159项测试、ESLint和生产构建。
- [ ] 浏览器实际画面复核（遵循用户要求，不启动可能长期等待的开发服务器）。

## 迪克头部移动速度调整

- [x] 将迪克头部实际速度从427.5 px/s降低为285 px/s。
- [x] 将2/3速度系数集中到迪克角色配置。
- [x] 同步头部运行时速度与生成时初始速度向量。
- [x] 完成迪克专项13项、全量157项测试、ESLint和生产构建。

## 箱子攻击动画与迪克头部血条

- [x] 艾德加攻击箱子时播放原两段围巾动画。
- [x] 普里莫攻击箱子时播放原拳风动画。
- [x] 保留远程角色攻击箱子的原飞行物表现，不添加箱子专属特效。
- [x] 在十人模式为迪克大招头部绘制实时血条，并统一两种模式的运行时生命比例。
- [x] 完成157项测试、ESLint和生产构建。
- [ ] 浏览器实际画面复核（遵循用户要求，不启动可能长期等待的开发服务器）。

## 单人荒野决斗AI敌人优先与伤害榜

- [x] 攻击范围内有敌人时覆盖箱子攻击目标。
- [x] 统计对敌方战斗单位造成的实际生命与护盾伤害，并排除箱子伤害。
- [x] 按伤害降序生成十人横向柱状图，显示角色名和数值。
- [x] 重复英雄按稳定槽位编号区分。
- [x] 完成3项专项回归及全量155项测试、ESLint和生产构建。
- [ ] 浏览器实际画面复核（遵循用户要求，不启动可能长期等待的开发服务器）。

## 单人荒野决斗头顶能量显示放大

- [x] 将角色头顶能量块图标从 36 px 放大到 72 px。
- [x] 将能量数量文字和描边同步放大一倍。
- [x] 调整整组位置与间距，保持角色头部间隙。
- [x] 完成 152 项测试、ESLint 和生产构建。

## P5D 单人荒野决斗地图、能量箱与能量块

- [x] 单人模式画布/竞技场/出生点扩大1.5倍，保持90秒无伤害缩圈。
- [x] 种子化生成15个3000生命箱子，并提供满足间距约束的备用网格。
- [x] 接入箱子伤害、单次掉落、角色死亡掉落和缩圈无掉落清理。
- [x] 实现能量块唯一拾取、线性攻击/生命加成、重开重置和不影响治疗/护盾。
- [x] 拆分AI移动/攻击目标，完成能量块 > 箱子 > 原逻辑优先级与200ms防抖。
- [x] 接入透明箱子/能量块资产、箱子血条及十名角色独立头顶计数。
- [x] 完成152项自动测试、lint和生产构建。
- [ ] 浏览器人工验收（两种安全后台启动均失败，未继续可能卡住的第三次尝试）。

## 格斯弹丸尺寸同步

- [x] 将格斯普通/满充能弹丸碰撞半径确认为 35 px。
- [x] 让 1v1 与十人模式的弹丸贴图按实时碰撞半径等比例缩放。
- [x] 增加配置值与两种场景缩放接线回归。

## 格斯实时护盾显示

- [x] 在 1v1 格斯血条右侧显示括号包围的实时护盾整数。
- [x] 在十人模式按格斯运行时实例显示并在死亡时隐藏。
- [x] 增加两种场景接线回归。

## 全局数值整数化

- [x] 伤害在统一倍率后四舍五入为整数。
- [x] 初始生命、治疗量、受伤前基准和最终生命统一四舍五入为整数。
- [x] 格斯护盾衰减与吸收量保持整数，避免小数溢出伤害。
- [x] 增加自动回归测试。

## P5C 格斯

- [x] 参照现有角色小球风格生成格斯透明基础小球资产。
- [x] 接入 1v1 与十人模式的格斯配置、选角、本体/弹丸/鬼魂图片和动作音效。
- [x] 实现种子化随机预判、三格命中充能、第四击生成鬼魂和运行时归属隔离。
- [x] 实现鬼魂拾取治疗、踩中后妙具全引爆、独立多枚伤害和缩圈/死亡清理。
- [x] 实现威胁型大招 AI、5200 独立线性衰减护盾、护盾期间 1.25 倍伤害和无伤害击退。
- [x] 在血条上方显示透明/黄色/红色三格充能条，并使用黄色满充能气球资产。
- [x] 新增 P5C 自动回归并完成全量测试、lint 和构建。
- [ ] 浏览器实机画面与音频复核（依用户要求不启动可能长期等待的开发服务器）。

## 全英雄攻击特效一致性

- [x] 为艾德加两段普攻增加精确到攻击者、目标和段数的表现事件。
- [x] 在 1v1 与十人模式中按角色实例分别管理艾德加围巾拳和普里莫拳风。
- [x] 补齐十人模式的艾德加妙具围巾、普里莫陨石预警和斯派克大招飞行小球。
- [x] 复核雪莉、艾德加、普里莫、斯派克和迪克的攻击/技能表现路径。
- [x] 增加多人同英雄与全角色特效接线回归测试。
- [ ] 浏览器实机画面复核（本轮依用户要求跳过常驻服务器启动，避免终端卡住）。

## 2026-07-25 Hidden per-round battle seeds

- [x] Hide the player-facing battle seed and generate a new internal seed per round.

## 2026-07-25 Approved low-white Spike Super asset

- [x] Use the approved low-white Spike Super field asset at runtime.

## 2026-07-25 Spike Super ground-layer correction

- [x] Render the Spike Super field beneath fighters and combat UI.

## 2026-07-25 Spike feedback readability and throw path

- [x] Merge same-frame damage/healing floats by fighter and type.
- [x] Reduce Spike Gadget trigger range to 225 px.
- [x] Add a subtle visual path for Spike Super's 500 ms throw.

## 2026-07-25 Spike split-contact and Gadget cleanup

- [x] Remove extra Gadget overlay; render only true supplied-needle projectiles.
- [x] Align split children to the child collision shell and cover multi-hit geometry with a test.

## 2026-07-25 Spike visual correction

- [x] Use supplied artwork for visible split needles, Gadget fan effect, and Super field effect.
- [x] Increase Spike normal-attack interval slightly to 1100 ms.

## P4A Spike

- [x] Add Spike selection, supplied art, requested normal/explosion audio routing, and compact portrait picker.

## 2026-07-23 Edgar striped-scarf normal-attack visuals

- [x] Replace flat purple normal-attack lines with two transparent purple-and-white striped scarf effect assets while retaining target-facing direction and object reuse.

## 2026-07-23 Edgar normal-attack ghosting fix

- [x] Remove normal-attack images containing a second Edgar body.
- [x] Pre-create and reuse exactly one left and one right Phaser Graphics scarf effect behind the existing Edgar ball.
- [x] Cancel and reset both scarf effects on attack completion, death, jump, result, restart, and scene shutdown.

## 2026-07-23 Edgar normal-attack artwork effect

- [x] Superseded: the full-character attack image was removed from the runtime path because it duplicated the fighter body.

## 2026-07-23 Result overlay layering and pure-black HP values

- [x] Render the winner overlay above fighters and all battle presentation objects.
- [x] Remove the light outline from the black fighter HP values.

## 2026-07-23 Compact top HUD and Shelly attack cadence

- [x] Compact the top name and charge display after moving fighter health bars into the arena.
- [x] Render the below-fighter HP value in black with a readable outline.
- [x] Shelly normal-attack cooldown uses the current configured value of 1000 ms.

## 2026-07-23 Hero voice, ability audio, and fighter health bars

- [x] Add supplied Shelly/Edgar normal-attack, super, and victory voice audio.
- [x] Place each fighter's health bar and HP value beneath its battle ball.

## 2026-07-22 Shelly super slow removal

- [x] Remove the opponent-slow effect from Shelly's super pellets without changing other super behavior.

## 2026-07-22 Fixed side spawns

- [x] Spawn Shelly and Edgar at fixed opposite arena sides while retaining seeded random starting directions.
- [x] Prevent a first-step Shelly normal attack caused by random close spawns.

## 2026-07-22 Melee attack sound reliability

- [x] Route Edgar's melee cue through a dedicated scene sound instance with an audible independent volume.

## 2026-07-22 Combat floating-number readability

- [x] Display resolved damage as red floating numbers.
- [x] Display Edgar lifesteal and Shelly passive healing as green floating numbers using actual healed health.

## 2026-07-22 Shared attack sound effects

- [x] Add one shared gun sound and one shared melee sound as project-local original WAV assets.
- [x] Emit one cue per attack action, not per pellet or per melee hit segment.

## 2026-07-22 Edgar landing synchronization

- [x] Drive Edgar's target-range landing point through the active jump interpolation rather than post-landing relocation.
- [x] Verify final animation/physics landing coordinates are identical.

## 2026-07-22 Arena audio and Edgar landing range

- [x] Replace the active arena image with the newly supplied background.
- [x] Add looping battle music and non-looping victory music limited to six seconds.
- [x] Keep Edgar super and successful scarf-gadget jump landings within normal-attack range without character overlap.

## 2026-07-22 Fighter transparency and HUD readability

- [x] Convert the edge-connected white/grey checkerboard background of the supplied fighter art to alpha transparency.
- [x] Load the transparent fighter textures instead of masking opaque RGB source images at runtime.
- [x] Separate HUD health, charge text, and charge bars into non-overlapping rows with text above graphics.

## 2026-07-22 Visual asset integration

- [x] Add the user-supplied Shelly, Edgar, scarf, and arena images to the single project under `public/assets/`.
- [x] Render circular fighter artwork, textured arena background, and textured Edgar scarf tether.
- [x] Make Edgar follow the target's instantaneous movement direction after super or successful gadget jump landing, with regression coverage.

## P0：建立可维护工程基线

- [ ] 在唯一工程目录初始化 Git。（受阻：当前环境找不到 `git` 命令）
- [x] 创建 Phaser 3 + TypeScript + Vite 工程。
- [x] 配置 TypeScript strict、ESLint 和 Vitest。
- [x] 创建 `src/`、`tests/`、`public/` 基础目录。
- [x] 建立 BootScene、BattleScene、ResultScene 空壳。
- [x] 建立 CharacterConfig、SkillConfig、BattleConfig 类型。
- [x] 创建 SeededRandom 并添加单元测试。
- [x] 创建竖屏逻辑画布和响应式缩放。
- [x] 使用几何占位符显示双方角色、竞技场和顶部 HUD。
- [x] 确保安装、测试、构建和 lint 全通过。
- [x] 更新项目状态与变更记录。

## P1：矩形场地自动碰撞战斗闭环

- [x] Fighter 实体、生命值与死亡停止。
- [x] 射手球和近战球测试配置。
- [x] 种子化初始位置和直线运动。
- [x] 矩形墙体反弹与圆形角色弹性碰撞。
- [x] 接触、邻近、远程攻击判断与冷却。
- [x] 直线远程弹体、命中和统一伤害。
- [x] 实时 HUD、死亡胜负、时限结算与重新开始。
- [x] 墙体、碰撞、攻击、弹道、结算与种子逻辑测试。
- [ ] Git 初始化。（受阻：当前环境找不到 `git` 命令）

## P2：短视频观感与扩展

### P2E：居中、跳跃免疫与埃德加近战修复

- [x] 修正艾德加 HUD 名称、雪莉普通弹最大飞行距离及艾德加围巾延伸动画。

- [x] CSS 作为唯一居中责任方，Phaser 保持 FIT 且使用 NO_CENTER。
- [x] 大招与围巾跳跃共享 isAirborne 弹丸免疫；围巾延伸不免疫。
- [x] 埃德加按距离连续触发双段普攻，攻击序列冷却为 500 ms。

### P2D：浏览器居中与首轮数值调整

- [x] Phaser 画布以 `FIT` / `CENTER_BOTH` 在真实 `#game-container` 中水平、垂直居中。
- [x] 所有伤害来源经统一 1/3 倍率与 `Math.round` 结算；普通攻击充能保持基础伤害节奏。
- [x] 雪莉妙具充能为 8 秒，埃德加妙具充能为 10 秒。

### P2C2：埃德加围巾妙具与拉拽跳跃

- [x] 修复围巾妙具无法启动的问题，并覆盖充能消耗及围巾命中后跳跃状态转换的回归测试。

### P2C1：埃德加跳跃框架与大招

- [x] 锁定目标位置与场内裁剪落点。
- [x] 500 ms 跳跃、120 ms 落地恢复、空中不可命中。
- [x] 2980 直接伤害或 1485 范围伤害（互斥）。
- [x] P2C1 自动测试与几何跳跃视觉。

### P2B：雪莉妙具、大招与减速系统

- [x] 通用动作状态与死亡锁定。
- [x] 雪莉 270 px / 220 ms 冲刺妙具。
- [x] 雪莉九发超级霰弹与大招优先级。
- [x] 可刷新、不叠加的 30% 减速状态。
- [x] P2B 自动测试与 HUD/几何反馈。

### P2A：英雄基础、普通攻击与充能框架

- [x] 1.5 倍初始化移速与高速子步进碰撞稳定性。
- [x] 雪莉五发扇形普通攻击与一次性低血量被动。
- [x] 埃德加两段普通攻击与仅普通攻击实际伤害生命偷取。
- [x] 大招、妙具独立充能系统与 HUD 显示（仅充能）。
- [x] 伤害来源与实际伤害结果。
- [x] P2A 自动测试。

- [ ] 冲锋类超级技能。
- [ ] 多弹道类超级技能。
- [ ] 击退、闪避和更稳定的路径选择。
- [ ] 结算动画和 2 秒停留。
- [ ] 录制模式与调试模式切换。
- [ ] 对局配置选择界面。
- [ ] 更多角色行为原型。
- [ ] 批量对局与自动重开。

## 明确不在当前范围

- [ ] 玩家操作模式。
- [ ] 多人联机。
- [ ] 3V3。
- [ ] 完整商业化系统。
- [ ] 自动抓取或分发游戏原始素材。
### P3A

- [x] Add Primo configuration, approved assets and audio.
- [x] Add independent two-sided character selection and replay/reselect flow.
- [x] Add unique fighter instance IDs for mirror matches.
- [x] Add Primo normal attack, Meteor gadget, jump, landing burn, and warning visual.
### Windows launcher

- [x] Add one-click hidden VBS start, port reuse protection, PID-scoped stop, logging, and desktop shortcut creation.

### P4B portrait arena

- [x] Reduce shared map bounds and update fixed horizontal spawn positions.
- [x] Separate HUD, arena, and bottom result-control vertical bands.
- [x] Add bounds/spawn/clipping regressions without changing combat configuration.

### 25% fighter-size synchronization

- [x] Scale fighter body visuals and collision radii together.
- [x] Scale body-bound projectile, tether, jump, and melee-effect dimensions.
- [x] Preserve independent area-effect radii and all non-size combat values.

### Hero asset directory normalization

- [x] Move active hero assets into same-level character directories.
- [x] Update preload paths and asset existence tests.
- [x] Remove unreferenced obsolete asset variants.

### P4C Tick

- [x] Add Tick configuration, compact selection entry, transparent normal/headless body art, mine/head art, and supplied audio.
- [x] Implement the cluster grenade and three independent equilateral-triangle mines with contact and lifetime explosions.
- [x] Implement the automatic one-second 50% shield, guaranteed end explosion, 130 px knockback, and post-knockback movement direction.
- [x] Implement one attackable 2000-HP tracking head at Edgar's actual speed, contact explosion, early-kill cancellation, and body texture restoration.
- [x] Prioritize a live opposing head only while it is inside the attacker's normal range.
- [x] Increase Spike split-spike travel distance from 190 to 237.5.
- [x] Add P4C automated regressions and browser visual/interaction verification.
- [x] Fix edge-contact mines exploding without damage by using explosion-circle versus fighter-circle intersection.
- [x] Rebalance Tick's head to 2000 HP and keep the current configurable 60%-of-flight linear lead to the cluster grenade.

### P5B mode selection and solo showdown

- [x] Add an explicit startup mode picker and destroy/recreate Phaser when changing aspect-ratio modes.
- [x] Preserve portrait 1v1 behavior while adding return-to-mode-selection controls.
- [x] Add an independent 2560 × 1440 landscape canvas and P1–P10 two-row hero picker with duplicate selections.
- [x] Add ten unique runtime fighters, seeded shuffled spawns, all-versus-all hostility, nearest-enemy AI, and existing in-range Tick-head priority.
- [x] Add the 90-second time-based rectangular hard boundary, outside mask, live collision correction, and small-region stability.
- [x] Apply live bounds to projectiles, throws, mines, persistent fields, summoned heads, Meteors, and jump landing points.
- [x] Record placements, continue after P1 elimination, and select victory/failure result audio from P1's final placement.
- [x] Generate and integrate the wide light-green arena background while retaining the centered translucent watermark.
- [x] Add P5B automated coverage and complete browser visual/interaction regression for both modes.
