import fs from 'node:fs';
import { createHash } from 'node:crypto';
import { Buffer } from 'node:buffer';
import console from 'node:console';
import ts from 'typescript';

const source = fs.readFileSync('src/data/characters.ts', 'utf8');
const js = ts.transpile(source, { module: ts.ModuleKind.ES2022 });
const { characters } = await import(`data:text/javascript;base64,${Buffer.from(js).toString('base64')}`);
const selected = Object.fromEntries(characters.map(c => [c.id, c]));
const migrated = JSON.parse(fs.readFileSync('BrawlerAutoBattleGodot/data/characters.json', 'utf8'));
if (JSON.stringify(selected) !== JSON.stringify(migrated)) throw new Error('Migrated stats differ from current legacy config');
const digest = path => createHash('sha256').update(fs.readFileSync(path)).digest('hex');
const assets = [];
for (const hero of characters.map(c => c.id)) {
  for (const name of fs.readdirSync(`public/assets/characters/${hero}`)) {
    assets.push([`public/assets/characters/${hero}/${name}`, `BrawlerAutoBattleGodot/assets/${hero}/${name}`]);
  }
}
for (const name of ['arena-light-green.png', 'arena-showdown-wide.png', 'battle-music.mp3', 'victory-music.mp3', 'showdown-failure.wav']) {
  assets.push([`public/assets/${name}`, `BrawlerAutoBattleGodot/assets/${name}`]);
}
for (const name of fs.readdirSync('public/assets/showdown')) assets.push([`public/assets/showdown/${name}`, `BrawlerAutoBattleGodot/assets/showdown/${name}`]);
const verifiedAssets = assets.map(([oldPath, newPath]) => {
  if (digest(oldPath) !== digest(newPath)) throw new Error(`Asset changed: ${newPath}`);
  return { source: oldPath, target: newPath, sha256: digest(newPath) };
});
const sources = [
  'src/main.ts', 'src/game/GameConfig.ts', 'src/game/constants.ts',
  'src/data/characters.ts', 'src/data/maps.ts', 'src/data/battles.ts',
  'src/entities/Fighter.ts', 'src/entities/Projectile.ts',
  ...['BattleManager', 'CombatSystem', 'AttackDecisionSystem', 'ActionStateSystem', 'MovementSystem',
    'ArenaCollisionSystem', 'FighterCollisionSystem', 'ProjectileSystem', 'DashSystem', 'JumpSystem',
    'TetherSystem', 'SuperChargeSystem', 'GadgetChargeSystem', 'SeededRandom'].map(name => `src/systems/${name}.ts`),
  'src/scenes/BattleScene.ts', 'src/ui/EdgarAttackVisualSystem.ts',
  ...['p2aHeroes', 'p2bSystems', 'p2c1Jump', 'p2c2Tether', 'p2dBalance', 'p2eFixes', 'p4bArena'].map(name => `tests/${name}.test.ts`),
];
const report = { status: 'PASS', characterConfigMatches: true, verifiedAssets,
  sourceSnapshot: sources.map(path => ({ path, sha256: digest(path) })) };
fs.writeFileSync('BrawlerAutoBattleGodot/evidence/legacy-audit.json', JSON.stringify(report, null, 2) + '\n');
console.log(`PASS: all seven configs match; ${verifiedAssets.length} assets match SHA-256; ${sources.length} source/test files recorded.`);
