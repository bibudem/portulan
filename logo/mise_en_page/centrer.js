// Centre le contenu d'après sa boîte réelle (getBBox), puis écrit le SVG final. Logo : boîte serrée + marge.
const { chromium } = require('playwright'); const fs=require('fs');
(async () => { const d=process.argv[2]; const jobs=JSON.parse(fs.readFileSync(d+'/var/jobs.json','utf8'));
 const b=await chromium.launch(); const p=await b.newPage();
 for (const [nom,W,H,fond,corps,maxH] of jobs){
  await p.setContent(`<svg xmlns="http://www.w3.org/2000/svg" width="3000" height="3000"><g id="c">${corps}</g></svg>`);
  const bb=await p.evaluate(()=>{const r=document.getElementById('c').getBBox();return {x:r.x,y:r.y,w:r.width,h:r.height};});
  let w=W,h=H,k=1,tx,ty;
  if(!W){ const m=12; w=Math.ceil(bb.w+2*m); h=Math.ceil(bb.h+2*m); tx=m-bb.x; ty=m-bb.y; }
  else { k=Math.min((H*maxH)/bb.h,(W*0.80)/bb.w); tx=(W-bb.w*k)/2-bb.x*k; ty=(H-bb.h*k)/2-bb.y*k; }
  const bg=fond?`<rect width="100%" height="100%" fill="${fond}"/>`:'';
  const svg=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}">${bg}<g transform="translate(${tx.toFixed(2)} ${ty.toFixed(2)}) scale(${k.toFixed(4)})">${corps}</g></svg>\n`;
  fs.writeFileSync(d+'/var/'+nom+'.svg',svg); console.log(nom,w,h,'k='+k.toFixed(3)); }
 await b.close(); })();
