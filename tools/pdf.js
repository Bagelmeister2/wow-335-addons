const {chromium}=require('playwright'),fs=require('fs');(async()=>{const [,,src,out]=process.argv;const b=await chromium.launch();
await Promise.all(fs.readdirSync(src).filter(f=>f.startsWith('doc-')).map(async f=>{const p=await b.newPage();await p.goto('file://'+src+'/'+f);const n=f.slice(4,-5);
await p.pdf({path:`${out}/${n}.pdf`,format:'Letter',printBackground:true,displayHeaderFooter:true,margin:{top:'0.7in',bottom:'0.7in',left:'0.75in',right:'0.75in'},headerTemplate:'<span></span>',
footerTemplate:`<div style="font:8px sans-serif;color:#666;width:100%;padding:0 .75in;display:flex;justify-content:space-between"><span>${n} 1.0.0 | WoW 3.3.5a (30300)</span><span>Page <span class="pageNumber"></span> of <span class="totalPages"></span></span></div>`})}));await b.close()})()
