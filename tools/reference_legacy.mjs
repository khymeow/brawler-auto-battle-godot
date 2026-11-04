import fs from 'node:fs';
import console from 'node:console';
import process from 'node:process';
import { pathToFileURL } from 'node:url';
import { build } from 'esbuild';
await build({ entryPoints: ['src/systems/BattleManager.ts'], bundle: true, platform: 'node', format: 'esm', outfile: '.tools/reference-core.mjs' });
const { BattleManager } = await import(pathToFileURL(`${process.cwd()}/.tools/reference-core.mjs`));
const ids = ['shelly','edgar','primo','spike','tick','gus','mortis'];
const cases = [];
for(const left of ids) for(const right of ids) {
  const b = new BattleManager({mode:'duel_1v1',leftCharacterId:left,rightCharacterId:right,mapId:'rectangle-arena',seed:42,maxDurationMs:60000});
  const snapshots=[];
  for(const at of [0,16,1000,8000,30000,60000]) {
    if(at>b.elapsedMs)b.update(at-b.elapsedMs);
    snapshots.push({at,elapsed:b.elapsedMs,winner:b.result?.winnerId??'',finished:!!b.result,
      fighters:b.fighters.map(f=>({uid:f.id,id:f.config.id,x:f.x,y:f.y,vx:f.velocityX,vy:f.velocityY,hp:f.health,super:f.superCharge,gadget:f.gadgetCharge}))});
  }
  cases.push({left,right,snapshots});
}
fs.writeFileSync('BrawlerAutoBattleGodot/evidence/legacy-reference.json',JSON.stringify(cases,null,2)+'\n');
console.log(`Captured ${cases.length} original pairings with 6 checkpoints.`);
