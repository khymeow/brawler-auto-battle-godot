# Fan Kit素材接入与验收（2026-10-28）

## 结果

按用户“已获官方授权、仅本地运行、不盈利、不上传”的说明，实际下载并接入8张官方PNG：通用超级技能图标及7英雄妙具图标。用于双人双方/十人P1充能HUD及0.55秒的真实施放提示。原文件没有裁切或重绘，保持透明通道和比例；没有上传、发布或客户端提取。

战斗相关关键词扩大搜索后仍未找到可直接使用的弹丸、近战、爆炸等动画序列。因此本轮官方接入是图标，原战斗贴图与原创程序效果保留；没有以图标代替实际弹道或冒充官方战斗动画。具体查询、ID及来源见[ART_SOURCES.md](ART_SOURCES.md)和[data/fankit_manifest.json](data/fankit_manifest.json)。

## 实际验证

| 项目 | 结果 | 内容 |
| --- | --- | --- |
| 素材来源、哈希、透明通道和加载 | PASS | 8文件SHA-256与清单相同；角点alpha=0；覆盖7英雄 |
| 七英雄真实妙具触发 | PASS | 实际技能系统消耗充能后显示对应标记，7张新增GPU截图 |
| 格斯普通命中不误播妙具 | PASS | gus_hit本身不触发标记，依据只读充能消耗判断 |
| 表现只读与生命周期 | PASS | 战斗/RNG不变，80次密集施放最多20标记；到期和重开清理 |
| Effects图形验证 | PASS | 19张GPU截图，见evidence/vfx-gallery.json |
| Visual界面验证 | PASS | 15张GPU截图、双窗口、菜单/选角/战斗/暂停/重开/结果 |
| Godot Verify | PASS | 15组1271断言、49局1v1/10局十人、PCK及包内菜单/双模式启动 |
| npm ci离线、npm test | PASS | 安装成功，22文件185测试；离线输出不作为漏洞审计 |
| npm run lint、npm run build | PASS | 保留原1.35MB大包提示 |
| 原7配置及54项本地素材一致性 | PASS | audit_legacy.mjs核对 |
| 官方战斗序列直接替换 | BLOCKED | 本次Fan Kit检索未找到适用序列文件 |
| 既有长时跨引擎等价 | FAIL | 上轮3/49配对胜者差异仍待定位，本轮未改模拟 |

## 实机截图

- [雪莉冲刺](evidence/vfx-official-gadget-shelly.png)
- [艾德加围巾](evidence/vfx-official-gadget-edgar.png)
- [普里莫陨石](evidence/vfx-official-gadget-primo.png)
- [斯派克妙具](evidence/vfx-official-gadget-spike.png)
- [迪克妙具](evidence/vfx-official-gadget-tick.png)
- [格斯鬼魂引爆](evidence/vfx-official-gadget-gus.png)
- [莫提斯攻速](evidence/vfx-official-gadget-mortis.png)
- [超级技能护盾](evidence/vfx-gus-shield.png)
- [十人P1技能HUD](evidence/vfx-showdown.png)

运行与检查命令：README中的启动游戏.cmd、tools/godot.ps1的Effects/Visual/Verify。图标仅提示自动施法，没有手动攻击交互。尚待用户实际体验动态观感。

## 修改文件清单

- 新增assets/fankit/{button_super,shelly_gadget_01,edgar_gadget_01,elprimo_gadget_02,spike_gadget_01,tick_gadget_02,gus_gadget_01,mortis_gadget_02}.png及各自.png.import。
- 新增data/fankit_manifest.json，记录8素材来源/ID/哈希与用途；旧asset_manifest与战斗配置不变。
- 修改ui/legacy_view.gd（显式加载、等比例图标和HUD）、ui/battle_vfx.gd（短暂施放标记）、tests/vfx_gallery.gd（素材/真施法/隔离检查）。
- 新增7张evidence/vfx-official-gadget-*.png；更新既有12张vfx-*.png、12张full-*.png及vfx-gallery.json。
- 文档：本文件、ART_SOURCES.md、README.md、VFX_REVIEW.md；根目录CODEX_TASK.md、PROJECT_STATUS.md、TODO.md、CHANGELOG.md、DECISIONS.md、ACCEPTANCE.md、ASSET_POLICY.md。

核心/技能模拟、原角色参数和旧Phaser源码/测试/资源未改动。下一步是取得适用的战斗序列后继续替换表现，以及单独定位既有长时对战差异。
