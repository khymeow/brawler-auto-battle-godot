# 火枪手双路线交付与验收

工程：`C:\brawler_auto_battle_docs\BrawlerAutoBattleGodot`。在原工程增量实现，没有建立第二套工程或修改旧Phaser源码。双击启动游戏.cmd；已运行Godot 4.7.2原生图形窗口和本地PCK。

## 选角与当前数值

1v1双方和十人槽位都只显示一个“火枪手”入口。点击后打开独立路线面板，选择觉醒或精英；不把两条路线分列为独立人物。选角代表图体现路线，但进入每局战斗都使用普通外观。支持镜像和十人重复选择。

旧七英雄数值在data/characters.json，未改；火枪手共享数值和路线在[data/musketeer.json](data/musketeer.json)，由character_catalog.gd合并，避免两路线散落重复基础值。

| 项目 | 当前配置 |
| --- | --- |
| 生命、基础/实际移速、碰撞半径 | 6200、230/345、67.5 |
| 所有形态普通攻击 | **1800**基础伤害、1000ms冷却、700射程、1000弹速、12.5弹丸半径 |
| 轻量预判 | 当前目标速度×飞行时间×随机0.12–0.28，上限85像素，加±1.2°偏差；种子可复现 |
| 觉醒 | 3次真实普通弹命中主战角色；3发独立狙击；基础伤害2880、弹速**18000**、最大射程2200、额外容差8 |
| 精英 | 存活5000ms切换；每局1次炮台机会，1000ms部署准备 |
| 炮台 | 4200生命、55半径、467射程、500ms攻击间隔、650普通伤害、900落地范围伤害、155范围 |
| 炮台存续 | **无时间消失、无生命衰减**；turretLifetimeMs=0表示无时限。可被击毁，主人死亡/对局结束/重开清理 |

默认1/3全局倍率下，火枪普通弹600、狙击960、炮台普通弹217、落地伤害300。用户最新1800伤害要求覆盖早先建议1600；无时限要求覆盖早先10000ms寿命建议。狙击/炮台独立伤害未随普通攻击变更。其余未指定适配值在配置provisional中注明暂定。

## 觉醒与炮台实现

觉醒计数只由真实普通弹命中增加，发射/落空/箱子/召唤物不增加。每颗弹仅处理一次；觉醒期间普通弹不积下一轮，狙击不计数。第三次命中切换外观和三发弹药，第三发狙击发射后立刻恢复普通形态，能重新累计。

瞄准方向根据当前相对运动估计，并限制在敌人当前方向±90°。方向选定后不转动，起点随角色平移，普攻和移动均不中断。有限射线胶囊使用双方相对运动连续检测：初始在线内不发射，离开后再进入才触发；高速从两侧跨过或女枪移动扫过也触发。每条线最多一次，按用户后续要求发后等待300ms再重新选线（sniperReselectDelayMs，暂定可调），独立于普通攻击冷却；下一发仍须穿线触发，首发不新增等待。新弹丸使用连续碰撞、边界/障碍裁剪，保持真实直线投射物，可躲开，不凭触线直接扣血。

精英变身保留生命、位置和身份，不叠加觉醒。AI在前方寻找合法炮台位置，优先覆盖敌人射程；到期允许合法备用位置，避免永久等待完美交战点。部署不停止女枪，准备结束后真实生成独立Fighter实体，落地伤害只结算一次。炮台静止射击、有自己的HP/弹丸，敌人在普通射程内可优先攻击，与迪克头部采用相同的局部目标让权。炮台不计入主要角色胜负、不掉落角色能量块，输出计入主人伤害榜。

召唤物受击统一不授予攻击者大招充能、格斯鬼魂进度或女枪觉醒进度；攻击主战角色仍可正常充能。该用户新增规则也适用于迪克头部。死亡召唤物不绘制灰色尸体或地面阴影，所属弹丸残留轨迹同步清理；与直接移除实体的渲染区域逐像素一致。

## 美术、表情和音效

用户提供的ZIP已在本地下载目录找到；原三张PNG和最新统一朝右合图保存在assets/musketeer/source。基于用户合图和原雪莉小球风格，用**内置imagegen**分别适配三张1254×1254 RGBA小球；均使用同135显示尺寸、同中心/脚底基准，默认朝右，转左只翻显示层，不改67.5碰撞半径。提示词与处理说明在[source/ART_PROMPTS.md](assets/musketeer/source/ART_PROMPTS.md)。这三张是风格适配图，不冒称官方原始资产。

另从[官方Fan Kit](https://fankit.supercell.com/d/BmehSDJrZNff/game-assets-1)实际下载以下PNG，详情和SHA-256见[data/musketeer_sources.json](data/musketeer_sources.json)：

| 用途 | 官方名称与资产ID | 实际处理 |
| --- | --- | --- |
| 普通胜利表情 | emote_musketeer_blow，50825 | 官方静态图，等比例气泡弹出/收回 |
| 觉醒胜利表情 | Emote_MusketeerEvo_ShootInRange，80234 | 官方静态图，射击靶场/皇冠图案，无自造角色动画 |
| 精英胜利表情 | emotes_heromusketeer_blowsmoke_dl，124462 | 官方静态图，等比例气泡弹出/收回 |
| 炮台 | Musketeer_Pose02_4K_turret，124531 | 官方透明PNG；使用页面CDN的800px版本，非第三方转载 |

Fan Kit详情确认表情文件为PNG；也实际查看了[Clashest表情库](https://clashest.com/emotes)，该库说明其画廊使用静态Fan Kit图。本次未取得三形态完整原版动态表情。当前是**原版静态图 + 原创UI气泡动画**，不是原版逐帧表情。炮台能力还对照[官方介绍](https://supercell.com/en/games/clashroyale/blog/release-notes/december-update-2025/)，RoyaleAPI仅用于补充参考，没有把其转载称为Fan Kit下载。

音效实际选用用户指定的[Henrylq/Clash-Royale-SFX](https://github.com/Henrylq/Clash-Royale-SFX)公开档案，属于第三方整理的游戏音效，**不是官方Fan Kit音频下载**。也检查了Benantana档案，最终只导入11项OGG，没有打包整套音效库：

| 游戏事件 | 原档案文件（Cards/Musketeer/，表情除外） |
| --- | --- |
| 普通射击、命中、出场 | musket_fire_02、musket_impact_01、musketeer_deploy_01 |
| 觉醒激活、狙击射击、狙击命中 | evo_musketeer_deploy_sfx_01、evo_musketeer_fire_01、evo_musketeer_hit_01 |
| 精英激活 | card_hero_musketeer_deploy_jingle_stereo |
| 炮台部署、射击 | card_hero_musketeer_skill_deploy、card_hero_musketeer_turret_shot |
| 觉醒表情 | Emotes/Musketeer/evo_shootinrange |
| 精英吹烟表情 | Emotes/Musketeer/blowsmoke |

普通表情的emo_01候选无法确认与选中图对应，因此未接入，使用无音效气泡；炮台摧毁专用声音未找到，保留视觉销毁，不硬配其他角色台词。已验证来源路径、哈希、音频可解码/时长及播放事件/静音节点；当前模型无法主观听辨音频，人工听感仍需用户确认。每个命中/技能事件仅触发一次；复用有限AudioStreamPlayer，不创建无限声源。原荒野角色获胜语音行为保留。

胜利表现由data/musketeer_presentation.json与ui/victory_presentation.gd配置。按胜利瞬间**实际形态**选择普通/觉醒/精英表情；觉醒路线三发耗尽后获胜使用普通表情。气泡显示3.5秒后收回，结果界面和重开/选角继续可用，横屏气泡避开排行榜与标题。

## 实际验证

| 验收 | 结果 |
| --- | --- |
| 原七英雄逻辑/移动/技能、配置与54素材一致性 | PASS：1271断言，audit_legacy核对 |
| 新路线、连续几何、弹道、炮台、召唤物不充能 | PASS：284专项断言；42局双人+1局十人均结束 |
| 极快狙击基本命中 | PASS：12个常规移动场景共28次合法碰线射击，28命中；不代表所有实战必定命中 |
| 原生图形/路线弹窗/三形态/表情/音频/清理 | PASS：92项检查、19张GPU截图；包含炮台与迪克头死亡渲染比较 |
| 原UI与特效回归 | PASS：17张UI、19张特效截图 |
| 构建与包内运行 | PASS：PCK菜单、双人、十人及火枪手双路线实际启动，包内精英变身且炮台=1 |
| 原npm安装、测试、Lint、构建 | PASS：离线安装；22文件185测试；保留1.35MB大包警告 |
| 原版完整动态表情、普通表情匹配声音、炮台摧毁专用声 | BLOCKED：本次未取得/未确认，按规定后备方案处理 |
| 历史长时跨引擎逐帧完全等价 | 未宣布完成；既有对照曾有3组胜者差异，且本轮新增召唤物充能规则是用户明确授权的差异 |

自动对战每路线对七英雄各3种子，未为理想胜率修改任何旧角色数值。觉醒5/21胜、平均22.59秒、27次觉醒/42发狙击；精英11/21胜、平均22.78秒、21/21局成功放炮台。每个对手的明细在evidence/musketeer-tests.json，不将小样本胜率当作最终平衡结论。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Musketeer
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Verify
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Visual
powershell -NoProfile -ExecutionPolicy Bypass -File BrawlerAutoBattleGodot/tools/godot.ps1 -Action Effects
```

图形证据：[选角](evidence/musketeer-selection.png)、[路线弹窗](evidence/musketeer-route-picker.png)、[普通开局](evidence/musketeer-both-normal-start.png)、[觉醒线](evidence/musketeer-evolution-aim.png)、[炮台](evidence/musketeer-turret-visible.png)、[28秒仍在](evidence/musketeer-turret-permanent.png)、[炮台死亡清理](evidence/musketeer-turret-dead-clean.png)、[迪克头死亡清理](evidence/musketeer-tick-head-dead-clean.png)、[普通表情](evidence/musketeer-victory-normal.png)、[觉醒表情](evidence/musketeer-victory-evolution.png)、[精英表情](evidence/musketeer-victory-hero.png)。

## 修改文件清单

- 新增core/character_catalog.gd、core/sniper_geometry.gd、skills/musketeer_system.gd及UID；修改core/game_session.gd、legacy_fighter.gd、legacy_battle.gd、legacy_projectiles.gd和skills/legacy_abilities.gd。
- 新增data/musketeer.json、musketeer_presentation.json、musketeer_sources.json；旧data/characters.json不变。
- 新增ui/musketeer_view.gd、ui/victory_presentation.gd及UID；修改ui/legacy_view.gd、ui/battle_vfx.gd、scenes/app.gd。
- 新增assets/musketeer下3张加工小球、4张官方PNG、11项OGG和原始用户素材/提示词，含必要.import；未把待审核普通表情声音留在运行目录。
- 新增tests/musketeer_suite.gd、tests/musketeer_ui.gd及UID；修改tests/full_ui.gd、tests/vfx_gallery.gd、tools/godot.ps1、export_presets.cfg。
- 新增evidence/musketeer-tests.json、musketeer-ui.json与19张musketeer-*.png；更新原UI/对局/特效结果和相关截图。控制台日志、构建与缓存按原忽略规则保留本地。
- 文档：本文件、Godot README/MUSKETEER_CHANGES.txt；根README、PROJECT_STATUS、TODO、CHANGELOG、DECISIONS、ACCEPTANCE、BALANCE、ASSET_POLICY、CODEX_TASK。

下一步：用户体验声音与实战读线观感；取得可用原版动态表情/缺失音效后可替换配置化表现层；历史长时对照问题继续单独跟进。没有制作独立EXE，继续使用现有便携Godot启动器与本地PCK。
