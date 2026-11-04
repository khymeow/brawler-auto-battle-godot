> 用户复核后的新授权：用户已明确回复“可以提交github了我检查完毕”。此前“P6仅本地、不再提交”的限制适用于审阅前阶段，现允许把已复核的P6版本追加提交至同一Private仓库main。原基线保留，不强推、不发布Release；保留本地原master与其他未提交工作。

# P6 官方素材登记（2026-11-04）

所有本轮新素材仅存本地，未再次提交/推送。遵循用户已说明的授权范围，仅本地非商业使用；未提取客户端。原始文件及清晰度保留，未覆盖任何角色图。机器可核对的 SHA-256/大小/来源/用途在 [official_art_sources.json](../data/official_art_sources.json)。

| 官方原名 / ID | 原格式与尺寸 | 本地路径（相对 Godot 工程） | 实际用途与整合状态 |
|---|---|---|---|
| nougat-extrablack.zip / 附件5905，内含 nougat-extrablack.ttf | ZIP 20,191B；TTF 33,284B | assets/official_fankit/originals/nougat-extrablack.zip；assets/official_fankit/fonts/nougat-extrablack.ttf | **已整合**，大标题、按钮、生命/伤害数字和名次 |
| lilitaone-regular.zip / 附件5906，内含 lilitaone-regular.ttf | ZIP 27,595B；TTF 47,952B | assets/official_fankit/originals/lilitaone-regular.zip；assets/official_fankit/fonts/lilitaone-regular.ttf | **已整合**，拉丁正文与HUD数字；中文回退微软雅黑 |
| showdown_icon / 47951 | PNG RGBA 159×181；7,348B | assets/official_fankit/originals/showdown_icon.png | **已整合**，首页单人荒野决斗模式卡、十人结算页 |
| icon_nano_power_cube / 158698 | PNG RGBA 240×240；11,054B | assets/official_fankit/originals/icon_nano_power_cube.png | **仅下载比较，未整合**，实际是白色能力UI图，未冒充绿色世界掉落物 |

字体来源：[Fan Kit 官方字体](https://fankit.supercell.com/d/YvtsWV4pUQVm/font#/basics/brawl-stars-fonts)。图标来源：[Showdown 搜索](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets?q=Showdown)、[cube 搜索](https://fankit.supercell.com/d/YvtsWV4pUQVm/game-assets?q=cube)。

已下载的原始PNG地址：[showdown_icon](https://media.ffycdn.net/eu/supercell/gnLJuR1DyYLMjRS3WjLL.png)、[nano power cube](https://media.ffycdn.net/eu/supercell/iNz6XcgoyJs7GEH5Nt2P.png)。原图实际尺寸与官方页面一致，未使用带 width 参数的放大缩略图。

## 实际检索记录与未选原因

| 类别 / 实际入口与关键词 | 观察到的内容 | 采用结果 |
|---|---|---|
| Game Assets → Maps & Banners | arena_info_1/2/3、img_gates、各赛季模式横幅；Showdown结果为banner_top_dog_showdown等 | 不是平铺地面，不作为可行走地图 |
| 全局 grass、terrain | esports_pin_grassroot、spray_propass_touchgrass；candyland_rainbow_lobby / candyland_lobby | 喷漆/表情/大厅，不替代地面 |
| UI Assets，power、cube | UI Assets大量角色全身图；power为红/蓝力量标；cube白色nano能力图 | 小球造型保留；绿色世界能量块保留用户图 |
| box | box_nori等MOV角色展示、icon_box、trick_box1、inbox及箱子表情 | 实际查看 icon_box /77483（142×200），是黄绿抽奖箱图，非场内木箱；仅临时下载比较，未导入。15个现有木箱保持 |
| Showdown 模式 | showdown_icon、trio_showdown_icon、showdown_plus_icon、loaded_showdown系列 | 只取实际单人模式图，不混入其他模式 |
| projectile | icon_nano_projectile_speed、power_icons_projectile_party、icon_power_card_projectile_double等能力图标 | 未找到可用的英雄弹丸序列，保留现有正确贴图/轨迹 |
| explosion | icon_nano_explosion、chester_super_button_explosion | 能力按钮，不是爆炸动画；未下载来冒充特效 |
| Font | Nougat、Lilita、日文字体、中文附件 NotoSansCJKjp-Regular (1).otf 15.67MB | 下载使用两套拉丁字体；中文附件未下载，保持系统中文回退 |
| 原项目资源扫描 | 角色小球、围巾/拳风/地雷/鬼魂/蝙蝠/场地、8官方技能图标、女枪4官方PNG、训练塔/竞技场/皇冠 | 复用，未重复下载或替换成完整人形 |

以上表示“本次检索没有找到适合项目的资源”，不声称官方库绝对不存在。没有遇到需要绕过登录/权限的资源；主要缺少匹配的地面、木箱/绿色能量块原图、可直接用的战斗动画序列。

## 原有官方资源的继续使用

- 8项通用大招/七英雄妙具图标：原文件与ID/SHA见 [fankit_manifest.json](../data/fankit_manifest.json)，继续用于技能HUD和真实施放提示。
- 女枪炮台、三形态表情：来源与原名见 [MUSKETEER.md](../MUSKETEER.md) 及 `data/musketeer_presentation.json`，未擅自替换。
- 训练国王塔、训练营展示、皇冠：来源见 [training_sources.json](../data/training_sources.json)，继续用于训练塔体/选人页/HUD。

## 导入与替代素材

- 新PNG保留Alpha与原尺寸，线性过滤，Godot无损2D导入，`fix_alpha_border=true`、无mipmap、无尺寸裁剪。未使用白底截图或强行抠图。
- 字体通过Godot FontFile接入，有明确中文fallback；官方拉丁字形与中文系统字形的区别保留记录。
- 地面是 **Godot原生SVG平涂近似** `assets/ui/arena-ground.svg`，768×768缓存纹理，不是下载的原版地面。原大背景留在磁盘作回滚对照，但不再占用绘制中的GPU纹理。
- 箱子/绿色能量块、小球、原有技能贴图均保留。缺少原版序列处沿用项目原创效果，只减少普遍命中碎光，不新增华丽技能。
- 官方实机宣传截图来自 [Supercell App Store 页面](https://apps.apple.com/us/app/brawl-stars/id1229016807)，仅在 `.tools/p6-gameplay-reference.webp` 作风格分析，未接入或打包为地图。
