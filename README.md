用户复核后已授权将当前P6版本追加提交至[同一Private仓库](https://github.com/khymeow/brawler-auto-battle-godot)。修改前基线6925036保留；下方“仅本地”是审阅前的阶段记录。

P6已完成本地美术整合：[交付/验收/限制](docs/P6_DELIVERY.md)、[素材来源](docs/OFFICIAL_ASSET_MANIFEST.md)、[11场景前后对照](evidence/p6-compare.html)。官方字体/荒野图标已实际使用，暗草地和Logo保留，战斗与原数值未改。Private远程仅有修改前基线，后续工作未提交。

# 荒野小球对战 · Godot 全功能迁移

已完成[游戏视觉统一升级](ART_POLISH.md)：原创大厅、三模式选角、角色定位/选中反馈、HUD/暂停/声音状态和胜者/伤害榜；战斗地图按最新反馈恢复原图亮度与中央Logo。双击“启动游戏.cmd”即可体验，战斗规则与数值未改。`tools/godot.ps1 -Action Polish`运行原生输入/图形验收。

新增[训练模式](TRAINING.md)：主菜单→训练模式→点击多张角色卡→开始训练。一个火枪手入口中可分别勾选觉醒/精英路线，均普通开局。玩家同队，只攻击中央国王塔（28000HP/220基础伤害）；阵亡1.5秒独立复活，塔毁完成，下方可重开/返回。训练参数在data/training.json，官方三图已实际接入。正常1v1/十人配置保留。

最新已加入[火枪手双路线](MUSKETEER.md)：先点普通“火枪手”入口，再选择觉醒/精英。共享普攻1800并带小幅种子预判；三命中觉醒/3发极快实体狙击；5秒精英/一次无时限可摧毁炮台。召唤物受击不给攻击者充能，死亡不留灰影。数值在data/musketeer.json，旧七英雄仍在data/characters.json；三形态图、声音和实际形态胜利表情已接入。

更新时间：2026-10-28。工程：`C:\brawler_auto_battle_docs\BrawlerAutoBattleGodot`。实测 Godot 4.7.2 stable / GDScript。

## 启动

双击本目录 **启动游戏.cmd**，或用Godot导入 `project.godot` 后按F5。启动器使用父目录 `.tools/godot/` 内的便携引擎；其他电脑可设置 `GODOT4_BIN` 指向Godot可执行文件。本目录运行不依赖Node、Phaser或父目录素材。

进入模式选择后配置英雄与赛制，再点击开始。角色全由AI控制。下方可重开、重选、返回模式，另有暂停与静音。1v1为1080×1920，十人为3840×2160，均等比适配窗口。

## 已迁移

已增强枪口、弹丸拖尾、近战弧光、命中、跳跃、陨石/爆炸、冲刺、护盾、地雷/鬼魂和浮字效果。随后依据用户已获官方授权、仅本地使用的说明，新增8张官方Fan Kit技能图标，用于七英雄充能HUD和短暂施放提示。战斗序列本次未找到，继续使用现有素材与原创代码效果；AI、伤害、移动和技能规则未改。见[来源记录](ART_SOURCES.md)、[官方素材接入验收](FANKIT_REVIEW.md)、[原特效验收](VFX_REVIEW.md)。

- 七英雄：雪莉、艾德加、普里莫、斯派克、迪克、格斯、莫提斯，配置逐字段来自当前原源码。
- 1v1独立双边选角、镜像、一局决胜/三局两胜、实时比分、中间局1.2秒续局、最终结算。
- 十人P1–P10选角、重复英雄、种子洗牌出生、最近敌人、90秒矩形缩圈、P1淘汰后观战与名次。
- 15箱、单次/死亡掉落、唯一拾取、线性成长、资源导航、近敌攻击优先、结算伤害榜。
- 主界面0%–200%伤害倍率，默认1/3，跨模式和重开保留；治疗不直接缩放。
- 原图片/音效、十人角色50%混音、音乐与结果声音、血量、护盾、鬼魂格、冲刺充能和能量显示。

**已去掉角色图片后面的红/青实色圆底，直接显示透明PNG。** 技能护盾/强化冲刺的临时圆环保留。

| 英雄 | 已迁移技能 |
| --- | --- |
| 雪莉 | 五发普攻、九发大招、8秒冲刺、一次性低血2340治疗；大招不减速 |
| 艾德加 | 500ms双段近战、35%实际伤害吸血、500ms超级跳跃、围巾敌/墙拉拽及380ms共享跳跃；腾空免疫子弹 |
| 普里莫 | 四拳、陨石预警/爆炸、变时跳跃、落地灼烧、受伤半效率充能 |
| 斯派克 | 母弹六针分裂、五针妙具、投掷后减速伤害场及治疗 |
| 迪克 | 60%时间预判、三角三地雷、减伤后爆破击退、可击杀追踪头部与目标优先 |
| 格斯 | 预判气球、三次充能后下次命中生成鬼魂、所属拾取/引爆、威胁护盾、衰减、击退与伤害加成 |
| 莫提斯 | 长冲刺充能、胶囊扫掠/每目标一次、强化减伤、矩形蝙蝠与英雄吸血、五秒攻速妙具和限定追击 |

## 原版规则与差异

第一阶段新增的主动接敌、撤离和900ms重定位已经删除。普通角色直线运动和碰撞反弹；只有资源导航或明确技能改变方向。莫提斯仅妙具期间持续追敌。近敌解除箱子站桩后恢复旧方向。

已复刻Mulberry32随机源、原16ms子步进与余量，以及原版弹丸当前位置圆形命中/寿命顺序。伤害统一缩放一次，箱子不产生英雄吸血、充能或伤害榜副作用。使用最新配置，例如格斯2000护盾/1000鬼魂治疗，莫提斯3000普攻/250与500冲刺/3000ms充能。

**长时间跨引擎逐帧一致尚未达标。** 49配对在0/16/1000/8000ms检查点血量完全一致、位置误差小于0.1px；完整时长22/49配对所有检查点满足标准，46/49最终胜者相同，3组胜者不同。Godot Vector2精度是可能因素，但未排除所有其他误差来源，不能声称差异全由精度造成。见 [comparison.json](evidence/comparison.json)。

菜单和特效由Godot重建，未逐像素复制。声音已接入，听感/手感仍需用户体验。未制作独立Windows EXE，现有工程和PCK均可用引擎启动。

## 验证

- Godot：15组、1271断言通过；49局完整1v1、10局十人均结算；含49配对原版开局检查。
- 图形：15张真实GPU截图，覆盖七英雄、菜单、选角、镜像、三局两胜、暂停、重开、伤害榜与390×844/1366×768。
- 7角色配置一致、54项素材SHA-256一致。
- PCK内菜单、1v1、十人均实际启动。已修复导出包目录枚举缺图问题，改用显式资源清单。
- 原版离线npm ci、185测试、ESLint、TS/Vite构建通过；旧1.35MB大包提示保留。离线安装输出不作为漏洞审计结论。

```powershell
# 在父仓库根目录执行
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Verify
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Visual
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Effects
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Musketeer
node BrawlerAutoBattleGodot/tools/audit_legacy.mjs
node BrawlerAutoBattleGodot/tools/reference_legacy.mjs
```

`Verify`检查导入、逻辑、场景、构建和包内双模式日志；`Visual`短时打开图形窗口并自动退出，测试静音。源码在core/legacy_*、skills/legacy_*，会话为core/game_session.gd，场景为scenes/app.gd，只读表现为ui/legacy_view.gd，配置和资源清单在data/。

详见 [迁移对照](MIGRATION.md) 和 [修改清单](CHANGED_FILES.md)。下一步优先定位长时对照差异、用户体验验收、Windows独立包。
