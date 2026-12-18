// App Store screenshot scenes (test copy only): index.html?shot=N
(async()=>{const m=/[?&]shot=(\d+)/.exec(location.search);if(!m)return;const n=+m[1],g=__game;g.STATS.endpoint='';
  const wait=t=>new Promise(r=>setTimeout(r,t));await wait(+(new URLSearchParams(location.search).get('w')||2500));
  try{speechSynthesis.speak=()=>{}}catch(_){}
  const st=k=>{for(let i=0;i<k;i++)g.step(1/60)},key=(c,d)=>window.dispatchEvent(new KeyboardEvent(d?'keydown':'keyup',{code:c}));
  g.save.calm=false;g.save.learn=false;g.save.boost=3;g.save.coins=1250;
  g.startGame();st(30);
  const drive=(x,z,h,v)=>{const c=g.P.car;c.x=x;c.z=z;c.y=g.groundH(x,z);c.vy=0;c.heading=h;c.vx=Math.sin(h)*v;c.vz=Math.cos(h)*v;c.trick=null;return c};
  const clear=(x,z,r)=>{for(const c of g.cars.slice())if(c!==g.P.car&&Math.hypot(c.x-x,c.z-z)<r){c.x+=999}};
  if(n===1){clear(-30,3.5,60);drive(-80,3.5,Math.PI/2,20);key('ArrowUp',1);st(40);const c=g.P.car;
    const others=g.cars.filter(o=>o!==c).slice(0,2);others.forEach((o,i)=>{o.x=c.x+16+i*7;o.z=3.5+(i?-3.5:3);o.y=0;o.vx=o.vz=0;o.ai=false;o.heading=i?0.3:-0.4});
    st(8);g.explode(others[0]);st(14);g.explode(others[1]);st(10)}
  else if(n===2){g.save.own=Object.keys(g.CT).filter(k=>g.CT[k].special);g.openGarage()}
  else if(n===3){g.setLearn(true);st(10);let k=0;do{g.newTask()}while(g.L.task.k!=='spell'&&k++<300);
    const t=g.L.task;drive(-75,3.5,Math.PI/2,12);st(5);const c=g.P.car,bs=g.lb.filter(b=>b.on);
    bs.forEach((b,i)=>{b.x=c.x+14+(i%4)*7;b.z=3.5+((i>>2)%2?-7:7)+(i%2?2:-2)});
    const first=bs.find(b=>b.val===t.word[0]);first.x=c.x+3;first.z=c.z;first.cool=0;st(26)}
  else if(n===4||n===5){const land=n===4?'dino':'snow',want=n===4?['dino','long','trike']:['penguin','snowman'];
    for(const k of Object.keys(g.LANDS)){g.setLand(k,true);if(!g.save.lands.includes(k))g.save.lands.push(k)}
    st(20);let ms=[];for(let i=0;i<30&&!ms.length;i++){st(10);ms=g.mons.filter(m=>m.on!==false&&want.includes(m.kind))}const m=ms[0];
    // park in front of an egg nest or an igloo, with the big creatures behind it, then pop the babies out
    const o=n===4?g.homes.find(o=>o.type==='nest'):g.homes.find(o=>o.type==='igloo'),h=n===4?Math.atan2(g.VOL.x-o.x,g.VOL.z-o.z):o.a+Math.PI;
    const at=(f,r)=>({x:o.dx+Math.sin(h)*f-Math.cos(h)*r,z:o.dz+Math.cos(h)*f+Math.sin(h)*r}); // f: beyond the home, r: to the right
    clear(o.x,o.z,45);const q=at(-13,-3);drive(q.x,q.z,h,0);st(70);
    ms.slice(0,3).forEach((k,i)=>Object.assign(k,at(n===4?9+i*2:7+i*3,[-9,8,15][i])));st(2);
    g.popHome(o);st(16);
    g.babies.filter(b=>b.on).forEach((b,i)=>{const s=at([-11.5,-10,-12][i],[-6.6,.6,3][i]);b.x=s.x;b.z=s.z;b.y=g.groundH(s.x,s.z)+(i===1?.5:0);
      b.g.position.set(b.x,b.y,b.z);b.g.rotation.y=h+Math.PI+[-.4,.2,.4][i]});}
  document.getElementById('toast').style.display='none';key('ArrowUp',0);g.renderer.render(g.scene,g.camera);window.__freeze(true);document.title='ready '+n;
})();
