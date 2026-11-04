# 三形态小球风格适配

执行：内置image_gen，经imagegen技能；不是CLI或官方原画提取。参考1是用户提供的user-three-forms.png，参考2是原有assets/shelly/shelly-ball-transparent.png。原始ZIP的三张小球与用户最新合图保存在本目录，未覆盖。运行时使用父目录musketeer-normal/evolution/hero.png，均1254×1254 RGBA，同尺寸显示、同碰撞中心，默认朝右；朝向左侧目标时仅显示层水平翻转。

三次分别生成一个形态，均要求真实透明背景。最终提示词使用如下模板，其中DETAIL分别替换下面三项。

Use case: style-transfer. Asset type: single transparent 2D game character sprite. Reference image 1 is the supplied three-form Musketeer character identity; create ONLY DETAIL. Reference image 2 is the EXISTING GAME style guide: compact circular ball body, oversized head, crisp bold black outer contour, clean simplified toon gradients, readable at 135 pixels. Adapt the selected form to match reference 2's degree of simplification and spherical silhouette. Preserve her exact established helmet, hair color, plume, original weapon, clothing and facial identity from reference 1. One character only, centered in a square with consistent modest padding, three-quarter view facing RIGHT, horizontal gun pointing right, compact ball lower body, no legs. Same head/body proportions and gun height as reference 2. Full plume and whole gun in frame. Genuine alpha transparent background, no ground, no decorative circle or badge behind character, no text, no watermark. Do not introduce extra weapons, outfit changes, emotes or other figures.

- normal DETAIL: the LEFT normal Musketeer: silver steel helmet, BLUE plume, PURPLE curled hair, blue cape and wooden musket with SILVER muzzle
- evolution DETAIL: the CENTER evolved Musketeer: silver steel helmet, PURPLE plume, magenta-purple curled hair, purple cape and long wooden sniper musket with GOLD trim and PURPLE glowing scope/muzzle
- hero DETAIL: the RIGHT Hero Musketeer: GOLD and ivory helmet, BLUE plume, GOLDEN blonde curled hair, luminous golden eyes, blue cape, gold-trimmed wooden musket with dark muzzle

没有将这些改绘小球称为官方原始PNG。炮台与三形态表情另从官方Fan Kit下载，保留原文件/来源记录。
