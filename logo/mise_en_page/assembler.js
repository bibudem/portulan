// A : slogan mis à la largeur d'encre exacte du nom, aligné sur son bord gauche, sous sa ligne de base.
const { chromium } = require('playwright'); const fs=require('fs');
(async () => { const d=process.argv[2]; const jobs=JSON.parse(fs.readFileSync(d+'/var/jobs.json','utf8'));
 const b=await chromium.launch(); const p=await b.newPage();
 for (const j of jobs){ const c=j[4]; if (typeof c==='string') continue;
  await p.setContent(`<svg xmlns="http://www.w3.org/2000/svg" width="3000" height="3000"><path id="m" d="${c.mot}"/><path id="s" d="${c.slogan}"/></svg>`);
  const [bm,bs]=await p.evaluate(()=>['m','s'].map(i=>{const r=document.getElementById(i).getBBox();return {x:r.x,y:r.y,w:r.width,h:r.height};}));
  const k=bm.w/bs.w, tx=bm.x-bs.x*k, ty=(bm.y+bm.h)+c.ecart-bs.y*k;
  j[4]=c.picto+`<path d="${c.mot}" fill="${c.enc}"/><g transform="translate(${tx.toFixed(2)} ${ty.toFixed(2)}) scale(${k.toFixed(4)})"><path d="${c.slogan}" fill="${c.enc}" fill-opacity=".72"/></g>`; }
 fs.writeFileSync(d+'/var/jobs.json',JSON.stringify(jobs)); await b.close(); })();
