# 战斗美术与素材来源（2026-10-28）

## 最新：按用户已获授权说明接入8张官方图标

用户明确说明获得官方授权，限定本游戏仅本地运行、不盈利、不上传。按该说明执行本地接入，不重复要求证明文件；本记录不表示独立审核过授权文件。上一轮等待授权状态已更新，下面的“官方新增0项”是历史记录。

来源为[官方Fan Kit素材库](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets)中可见图片的官方CDN地址。文件保存在assets/fankit；页面、CDN、ID、SHA-256、字节数和用途见[data/fankit_manifest.json](data/fankit_manifest.json)。PNG未裁切重绘，保留透明通道和比例。未上传发布或抽取客户端。

| 文件 | 官方ID | 用途 |
| --- | --- | --- |
| button_super.png | 47894 | 超级技能HUD与真实施放标记 |
| shelly_gadget_01.png | 48301 | 雪莉冲刺妙具标识 |
| edgar_gadget_01.png | 48263 | 艾德加妙具标识；围巾机制不因图标而改变 |
| elprimo_gadget_02.png | 48265 | 普里莫陨石妙具标识 |
| spike_gadget_01.png | 48303 | 斯派克妙具标识 |
| tick_gadget_02.png | 48311 | 迪克妙具标识 |
| gus_gadget_01.png | 47065 | 格斯鬼魂引爆标识 |
| mortis_gadget_02.png | 48289 | 莫提斯攻速妙具标识 |

图标用于双人双方/十人P1充能HUD及0.55秒施放提示，不是手动操作按钮，也不是弹道、爆炸等战斗序列。资源通过显式清单加载并包含于本地PCK。

## 本轮扩大检索

| 查询/分类 | 本次可见结果 |
| --- | --- |
| projectile | icon_nano_projectile_size/speed、icon_skill_type_projectile等图标 |
| explosion | icon_nano_explosion、chester_super_button_explosion等图标 |
| vfx、shockwave | 页面未找到匹配 |
| particle | prestige_particles_fly_01音频结果 |
| scarf | edgar_win、edgar_lose展示GIF |
| attack | 主要返回其他库的攻击音频结果 |
| trail | trail_run关卡/玩家图标 |
| hit | nano命中效果图标，以及名称含white的无关结果 |
| 七英雄 + Gadgets | 找到并接入上述7张妙具PNG |

查询链接格式为素材库后附`?q=关键词`；角色妙具另加`&asset-type18=Gadgets`。这些结果不证明库中绝无其他战斗序列，但本次仍未发现可直接使用的弹丸、挥击、爆炸或护盾序列。未将图标或Win/Lose GIF冒充战斗动画，原战斗资产/原创程序效果保留。

下一步取决于可用战斗序列文件。若后续取得对应资源包，再按帧率、锚点和朝向接入独立表现层；没有声称已完成原版战斗特效替换。验收与修改清单见[FANKIT_REVIEW.md](FANKIT_REVIEW.md)。

## 上一轮调查与实现（历史）

按用户要求调查[Supercell Fan Kit素材库](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets)，并阅读[官方Fan Content Policy](https://supercell.com/en/fan-content-policy/)。本轮新增官方素材：**0项**；没有提取游戏客户端资源。

## 实际调查

动态素材库页面显示9609项资产，分类包括Animations、Brawler Portraits、Gadgets、Icons & Buttons、Pins、Skins、Star Powers和UI Assets等。数量是访问时页面显示值，不能据此认为已逐项审查。

| 查看内容 | 本次可见结果 | 适用判断 |
| --- | --- | --- |
| Animations分类 | Gigi、Ziggy、Mina等Win/Lose GIF | 展示/胜负动画，并非已确认可接入的攻击序列 |
| [Animations + attack](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets?asset-type18=Animations&q=attack) | 页面提示无匹配 | 本次未找到所需序列 |
| [effect搜索](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets?q=effect) | icon_nano_area_effect（240×240 PNG）、lantern_brawl_lobby（1920×1080 PNG） | 图标/背景，不作为攻击特效贴图 |
| [bullet搜索](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets?q=bullet) | rico_bullet_01与wood/rock/metal/grass等OGG音效 | 不是弹丸视觉序列 |

这些查询不证明库中绝无其他战斗素材。未进行全站批量下载、未接受额外授权条款，也未将这些查询结果打包进项目。

## 使用边界与本轮实现

官方政策明确限制将Supercell Assets用于基于其角色制作的新游戏，免费也不自动豁免；同时限制未经许可修改资产。因此公开Fan Kit下载本身不足以证明适用于此Godot游戏的许可。本轮采用现有已获准本地素材和原创代码效果，没有声称拿到了原版战斗序列或额外游戏使用权。

- 现有图片/音频：54项原工程本地资源，不变更文件内容；清单及SHA-256见data/asset_manifest.json与evidence/legacy-audit.json。
- 新效果：ui/battle_vfx.gd原创运行时绘制，含圆头弹丸、渐隐拖尾、星形枪口、近战弧线、粒子、落点/陨石预警、冲击波、护盾高光等；不是官方美术提取物。
- 新验收截图：Godot GPU实际渲染的游戏画面，保存在evidence/vfx-*.png。

若后续提供适用于本游戏的明确授权与对应素材，再按角色、锚点、帧率和透明通道逐项替换表现层。现有本地素材的使用仍依赖其原始授权范围，本记录不扩张授权。
