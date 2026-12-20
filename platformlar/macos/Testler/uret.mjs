import { ILLER } from "./iller.mjs";
import { times } from "/home/claude/yasam-rehberi/www/js/vakit.js";
const out = [];
for (const [ad, lat, lon] of ILLER) for (let i = 0; i < 29; i++) {
  const d = new Date(2027, 1, 8 + i, 12); const t = times(lat, lon, d);
  out.push([ad, lat, lon, d.getFullYear(), d.getMonth() + 1, d.getDate(), ...["imsak","gunes","ogle","ikindi","aksam","yatsi"].map(k => Math.round(t[k].getTime() / 1000))]);
}
// ay düzeltmesi
for (const r of out) { const g = r[5]; }
process.stdout.write(JSON.stringify(out));
