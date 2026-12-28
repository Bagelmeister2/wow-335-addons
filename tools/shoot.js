const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const d=__dirname,out=process.argv[2];
await Promise.all(process.argv.slice(3).map(async s=>{const p=await b.newPage({viewport:{width:1280,height:720},deviceScaleFactor:2});await p.goto('file://'+d+'/'+s+'.html');
const [x,y,w,h]=(await p.getAttribute('meta[name=crop]','content')).split(',').map(Number);
await p.evaluate(([x,y,w,h])=>{const e=document.createElement('div');e.textContent='SIMULATED RENDER - NOT IN-GAME';e.style.cssText=`right:${1280-x-w}px;bottom:${720-y-h}px;font-size:9px;color:#fff;background:#8a1f1f;padding:2px 6px;z-index:9`;document.body.append(e)},[x,y,w,h]);
await p.screenshot({path:out+'/'+s+'.png',clip:{x,y,width:w,height:h}})}));await b.close()})()
