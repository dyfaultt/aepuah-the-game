// Original deterministic swarm sound design. Run with Node; no sample libraries.
import { writeFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
const directory = new URL('../game/sound/', import.meta.url);
await mkdir(directory, { recursive: true });
const rate = 24000;
let state = 7919;
function noise() { state = (Math.imul(state, 1664525) + 1013904223) | 0; return (state >>> 0) / 2147483648 - 1; }
function tone(hz, t) { return Math.sin(2 * Math.PI * hz * t); }
async function wav(name, seconds, sample) {
  const count = Math.round(rate * seconds);
  const bytes = Buffer.alloc(44 + count * 2);
  bytes.write('RIFF'); bytes.writeUInt32LE(bytes.length - 8, 4); bytes.write('WAVEfmt ', 8);
  bytes.writeUInt32LE(16, 16); bytes.writeUInt16LE(1, 20); bytes.writeUInt16LE(1, 22);
  bytes.writeUInt32LE(rate, 24); bytes.writeUInt32LE(rate * 2, 28); bytes.writeUInt16LE(2, 32); bytes.writeUInt16LE(16, 34);
  bytes.write('data', 36); bytes.writeUInt32LE(count * 2, 40);
  let filtered = 0;
  for (let i = 0; i < count; i++) {
    filtered = .92 * filtered + .08 * noise();
    const t = i / rate, u = i / count;
    bytes.writeInt16LE(Math.round(27500 * Math.tanh(sample(t, u, filtered))), 44 + i * 2);
  }
  await writeFile(new URL(`${name}.wav`, directory), bytes);
}
await wav('hive_awaken', 1.4, (t,u,n) => {
  const swell = Math.min(1,t*30) * (1-u)**1.2;
  const plunge = Math.sin(2*Math.PI*(100*t-24*t*t));
  const wings = (tone(173,t)+.45*tone(347,t))*(.65+.35*tone(19,t));
  return swell*(.6*plunge+.22*wings+1.4*n)+.23*tone(43,t)*Math.sin(Math.PI*u);
});
await wav('hive_spear', .34, (t,u,n) => Math.min(1,t*100)*(1-u)**1.5*(1.9*n+.34*Math.sin(2*Math.PI*(540*t-530*t*t))+.13*tone(190,t)));
await wav('hive_shift', .72, (t,u,n) => Math.min(1,t*110)*(1-u)**1.5*(.7*Math.sin(2*Math.PI*(110*t-47*t*t))+1.9*n+.15*tone(271,t)*(1-u)));
await wav('hive_swap', .28, (t,u,n) => Math.sin(Math.PI*u)**1.3*(1.7*n+.26*Math.sin(2*Math.PI*(390*t-450*t*t))));
await wav('hive_finish', .52, (t,u,n) => Math.min(1,t*95)*(1-u)**1.8*(.66*Math.sin(2*Math.PI*(87*t-36*t*t))+1.5*n+.13*tone(181,t)));
await wav('hive_loop', 4, (t) => {
  const pulse=.65+.17*tone(3,t)+.08*tone(7,t);
  return pulse*(.24*tone(83,t)+.18*tone(167,t)+.10*tone(251,t)+.055*tone(421,t))+.07*tone(41,t);
});
console.log(`Created six original swarm sounds in ${fileURLToPath(directory)}`);
