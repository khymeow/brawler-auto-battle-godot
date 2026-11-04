# 攻击与技能特效验收（2026-10-28）

本文件记录上一轮原创程序特效优化。随后用户说明已获官方授权，现已接入8张官方技能图标，当前图形验证扩展到19张；最新状态与修改清单见[FANKIT_REVIEW.md](FANKIT_REVIEW.md)。下方0项官方新增和12张截图为上一轮历史结果。

## 实际改动

七英雄共用只读特效层，复用现有围巾、拳风、地雷、气球、蝙蝠等素材，增加原创枪口/弹道、挥击、命中、跳跃、冲刺、陨石和护盾动态效果。伤害/治疗浮字错开并加阴影。没有新增官方素材、常驻角色实色圆底或战斗规则。

独立表现RNG不消耗模拟随机数；粒子/拖尾/瞬时效果限420/240/96，短生命周期自动清理，每局重置。核心、技能、数据配置和旧Phaser文件均未改动。

## 实际运行

| 项目 | 结果 |
| --- | --- |
| npm ci --offline --cache .tools/npm-cache | PASS；离线结果不作为漏洞审计 |
| npm test | PASS：22文件185测试 |
| npm run lint、npm run build | PASS；保留1.35MB大包警告 |
| Godot工具 -Action Verify | PASS：导入、15组1271断言、49局1v1/10局十人、PCK、包内菜单及双模式启动 |
| Godot工具 -Action Effects | PASS：12张GPU截图、表现不写战斗/RNG、回收上限和重开清理 |
| Godot工具 -Action Visual | PASS：15张UI截图、双窗口适配、暂停/重开/选角/结算 |
| 官方新资产直接集成 | BLOCKED：未确认适用游戏许可；本次未找到可直接使用的战斗序列 |
| 上轮长时跨引擎等价 | FAIL：仍有3/49组最终胜者差异，本轮未改模拟 |

运行命令位于README。机器结果：evidence/full-tests.json、full-battles.json、full-ui.json、vfx-gallery.json。未生成独立EXE，继续双击启动游戏.cmd运行。

## 图形证据

以下为真实Godot渲染，按16ms分步播放真实技能，固定场景位置便于观察；不是概念图。

- [雪莉普攻](evidence/vfx-shelly-normal.png) / [大招](evidence/vfx-shelly-super.png)
- [艾德加近战](evidence/vfx-edgar-melee.png) / [跳跃](evidence/vfx-edgar-jump.png)
- [普里莫陨石](evidence/vfx-primo-meteor.png) / [爆炸](evidence/vfx-primo-impact.png)
- [斯派克持续场](evidence/vfx-spike-field.png) / [迪克地雷](evidence/vfx-tick-mines.png)
- [格斯护盾](evidence/vfx-gus-shield.png)
- [莫提斯冲刺](evidence/vfx-mortis-dash.png) / [蝙蝠](evidence/vfx-mortis-bats.png)
- [十人模式](evidence/vfx-showdown.png)

## 修改文件清单

- 新增：ui/battle_vfx.gd及.uid，tests/vfx_gallery.gd及.uid。
- 修改：ui/legacy_view.gd、scenes/app.gd、tools/godot.ps1。
- 新增证据：evidence/vfx-gallery.json与上述12张vfx-*.png；更新11张full-*.png战斗/窗口图。
- 文档：本文件、ART_SOURCES.md、README.md；根目录PROJECT_STATUS.md、TODO.md、CHANGELOG.md、DECISIONS.md、ACCEPTANCE.md、ASSET_POLICY.md、CODEX_TASK.md。

剩余：用户体验动态观感和十人密集画面；跨引擎长时差异继续定位；官方新资产需要适用于本游戏的明确授权证据。
