// Original deterministic Reaper sound design. No third-party samples.
import { writeFile, mkdir } from 'node:fs/promises';
const directory = new URL('../game/sound/', import.meta.url);
await mkdir(directory, { recursive: true });
const rate=24000;
let seed=131071;
const noise=()=>((seed=(Math.imul(seed,1664525)+1013904223)|0)>>>0)/2147483648-1;
const sine=(hz,t)=>Math.sin(2*Math.PI*hz*t);
async function wav(name,seconds,sample,loop=false){
  const count=Math.round(rate*seconds), bytes=Buffer.alloc(44+count*2);
  bytes.write('RIFF');bytes.writeUInt32LE(bytes.length-8,4);bytes.write('WAVEfmt ',8);
  bytes.writeUInt32LE(16,16);bytes.writeUInt16LE(1,20);bytes.writeUInt16LE(1,22);
  bytes.writeUInt32LE(rate,24);bytes.writeUInt32LE(rate*2,28);bytes.writeUInt16LE(2,32);bytes.writeUInt16LE(16,34);
  bytes.write('data',36);bytes.writeUInt32LE(count*2,40);
  let low=0;
  for(let i=0;i<count;i++){
    low=low*.985+noise()*.015;
    const t=i/rate,u=i/count;
    const edge=loop?1:Math.min(1,t*50,(seconds-t)*12);
    bytes.writeInt16LE(Math.round(24500*Math.tanh(sample(t,u,low))*edge),44+i*2);
  }
  await writeFile(new URL(`${name}.wav`,directory),bytes);
}
await wav('reaper_arrival',3.2,(t,u,n)=>{
  const swell=Math.sin(Math.PI*u)**.55;
  const choir=(sine(110,t)+.34*sine(164.81,t)+.25*sine(220.1,t))*(.8+.2*sine(1.25,t));
  const bell=Math.exp(-t*1.9)*(sine(55,t)+.45*sine(143,t)+.23*sine(311,t));
  return .27*choir*swell+.49*bell+.28*sine(31,t)*Math.exp(-u*1.1)+n*3*swell;
});
await wav('reaper_warning',2.1,(t,u,n)=>{
  const pulse=Math.exp(-((t%.65)*5));
  return (.38*sine(73.42,t)+.19*sine(110,t)+.1*sine(146.84,t))*pulse+.22*sine(36.7,t)*(1-u)+n*2.4*Math.sin(Math.PI*u);
});
await wav('reaper_impact',1.5,(t,u,n)=>{
  const hit=Math.exp(-t*5), tail=Math.exp(-t*2.8);
  return .8*Math.sin(2*Math.PI*(70*t-17*t*t))*hit+.24*sine(31,t)*tail+n*(8*hit+2*tail)+.07*sine(217,t)*Math.exp(-t*16);
});
// Integer-cycle oscillators make a seamless, quiet, four-second storm bed.
await wav('reaper_storm',4,(t)=>{
  const wind=.7+.17*sine(.25,t)+.1*sine(.75,t);
  return wind*(.14*sine(37,t)+.09*sine(74.25,t)+.05*sine(111.5,t))+.05*sine(188,t)*(1+.2*sine(3,t));
},true);
console.log('Created four original Reaper sounds.');
