// Run from the repository root. This reads legacy config; it never writes to it.
import fs from 'node:fs';
import { Buffer } from 'node:buffer';
import console from 'node:console';
import ts from 'typescript';
const source = fs.readFileSync('src/data/characters.ts', 'utf8');
const js = ts.transpile(source, { module: ts.ModuleKind.ES2022 });
const { characters } = await import(`data:text/javascript;base64,${Buffer.from(js).toString('base64')}`);
const selected = Object.fromEntries(characters.map(c => [c.id, c]));
fs.writeFileSync('BrawlerAutoBattleGodot/data/characters.json', JSON.stringify(selected, null, 2) + '\n');
for (const id of characters.map(c => c.id)) {
  fs.cpSync(`public/assets/characters/${id}`, `BrawlerAutoBattleGodot/assets/${id}`, { recursive: true });
}
for (const asset of ['arena-light-green.png', 'arena-showdown-wide.png', 'battle-music.mp3', 'victory-music.mp3', 'showdown-failure.wav']) {
  fs.copyFileSync(`public/assets/${asset}`, `BrawlerAutoBattleGodot/assets/${asset}`);
}
fs.cpSync('public/assets/showdown', 'BrawlerAutoBattleGodot/assets/showdown', { recursive: true });
const powerSource = fs.readFileSync('src/data/showdownPower.ts', 'utf8');
const powerJs = ts.transpile(powerSource, { module: ts.ModuleKind.ES2022 });
const { SHOWDOWN_POWER_CONFIG } = await import(`data:text/javascript;base64,${Buffer.from(powerJs).toString('base64')}`);
fs.writeFileSync('BrawlerAutoBattleGodot/data/showdown_power.json', JSON.stringify(SHOWDOWN_POWER_CONFIG, null, 2) + '\n');
const images = [];
function imageManifest(directory, relative = '') {
  for (const item of fs.readdirSync(directory, { withFileTypes: true })) {
    const name = relative ? `${relative}/${item.name}` : item.name;
    if (item.isDirectory()) imageManifest(`${directory}/${item.name}`, name);
    else if (item.name.endsWith('.png')) images.push(`res://assets/${name}`);
  }
}
imageManifest('BrawlerAutoBattleGodot/assets');
fs.writeFileSync('BrawlerAutoBattleGodot/data/asset_manifest.json', JSON.stringify(images, null, 2) + '\n');
console.log('Extracted all seven configs, power configuration and approved local assets.');
