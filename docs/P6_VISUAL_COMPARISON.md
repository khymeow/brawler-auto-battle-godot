# P6 修改前后对照

打开 [双列实机对照页](../evidence/p6-compare.html) 可逐场景查看原图；以下均为真实Godot GPU截图，seed77。

| 场景 | 修改前 | 修改后 |
|---|---|---|
| 首页 | [原图](../evidence/p6-before/01-home.png) | [P6](../evidence/p6-after/01-home.png) |
| 1v1角色选择 | [原图](../evidence/p6-before/02-duel-select.png) | [P6](../evidence/p6-after/02-duel-select.png) |
| 1v1战斗 | [原图](../evidence/p6-before/03-duel-battle.png) | [P6](../evidence/p6-after/03-duel-battle.png) |
| 十人自由选角 | [原图](../evidence/p6-before/04-showdown-select.png) | [P6](../evidence/p6-after/04-showdown-select.png) |
| 角色与15箱 | [原图](../evidence/p6-before/05-showdown-boxes.png) | [P6](../evidence/p6-after/05-showdown-boxes.png) |
| 箱毁掉落 | [原图](../evidence/p6-before/06-cube-drop.png) | [P6](../evidence/p6-after/06-cube-drop.png) |
| 拾取能量 | [原图](../evidence/p6-before/07-cube-picked.png) | [P6](../evidence/p6-after/07-cube-picked.png) |
| 多人混战 | [原图](../evidence/p6-before/08-melee.png) | [P6](../evidence/p6-after/08-melee.png) |
| 70秒矩形缩圈 | [原图](../evidence/p6-before/10-late-shrink.png) | [P6](../evidence/p6-after/10-late-shrink.png) |
| 1v1结算 | [原图](../evidence/p6-before/09-duel-result.png) | [P6](../evidence/p6-after/09-duel-result.png) |
| 十人P1排名 | [原图](../evidence/p6-before/11-showdown-result.png) | [P6](../evidence/p6-after/11-showdown-result.png) |

对照脚本在当前工作区 `.tools/p6_capture.gd`；复用原生场景与真实Battle，固定种子、时间和资源布置，没有生产战斗逻辑分支。
原首页角色浮动为表现时钟，允许轻微垂直差异；不将截图相似误称逐帧模拟等价。
新增世界姓名、描边生命/伤害、非零能量提示、P1名次突出；地面仍是原生近似，没有声称是官方地图纹理。