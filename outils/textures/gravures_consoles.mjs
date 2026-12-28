// Consoles operateur : les 5 consoles sont identiques, une planche sert pour toutes (decalage dans projection.json > instances).
const S='#22262b';
export const consoles=objets=>{const o1=objets.get('CONSOLE_1');if(!o1)return[];const X=o1.origine[0];
 const BAS={o:[X,.778,-.0557],u:[1,0,0],v:[0,.66437,.74740],n:[0,-.74740,.66437]},HAUT={o:[X+.39,.8895,.2603],u:[1,0,0],v:[0,.1411,.99],n:[0,-.99,.1411]};
 const y=(F,Y,Z)=>(Y-F.o[1])*F.v[1]+(Z-F.o[2])*F.v[2],b=(Y,Z)=>y(BAS,Y,Z),h=(Y,Z)=>y(HAUT,Y,Z);
 const instances=[1,2,3,4,5].map(i=>objets.get('CONSOLE_'+i)).filter(Boolean).map(o=>({objet:o.nom,decalage:o.origine.map((c,k)=>+(c-o1.origine[k]).toFixed(5))}));
 const A=(t,x,yy,dir,hh=.0021,c)=>({t,x,y:yy,dir,h:hh,c});
 // Les touches portent leur nom elles-memes (atlas des touches) : ici, seulement les molettes, l'interrupteur et le selecteur.
 const radio=(x0,x,titre,T)=>({x,y:0,w:titre=='RADIO'?.175:.140,h:.145,titre,autour:T.map((t,i)=>A(t,x0[i%2],i<2?b(.804,-.017):b(.738,-.092),i<2?'bas':'haut'))});
 const D=50*Math.PI/180,ox=b(.772,-.042);
 return[
 {nom:'CONSOLE_RADIOS',piece:'CONSOLE_1',frame:BAS,x0:3.771-X,y0:-.085,w:.34,h:.17,W:2048,H:1024,instances,plaques:[
  radio([-.456,-.315],-.385,'RADIO',['VOL','SQL','CHAN','BRT']),radio([-.268,-.162],-.215,'INTERPHONE',['VOL','MIC','RINGER','BRT'])]},
 {nom:'CONSOLE_AUDIO',piece:'CONSOLE_1',frame:BAS,x0:4.127-X,y0:-.075,w:.60,h:.15,W:4096,H:1024,instances,plaques:[
  {x:0,y:0,w:.24,h:.145,titre:'OPERATOR STATION',c:S,zones:[{x:0,y:-.0225,w:.224,titre:'DISPLAY',c:S}],autour:[A("CAM BRT",-.0605,.0245,"bas",.0021,S),A("CAM CONT",-.0605,-.0035,"bas",.0021,S),A('MISSION TIME',.02,b(.788,-.043),'bas',.0024,S),A('ON',-.094,-.0435,'haut',.0021,S),A('OFF',-.094,-.0435,'bas',.0021,S),A('BRT',.0985,-.0435,'bas',.0022,S)]},
  {x:.23,y:0,w:.18,h:.145,titre:'AUDIO',autour:['VOL','SQL','LIGHT'].map((t,i)=>A(t,.18+.05*i,b(.741,-.089),'bas',.0022))},
  {x:.405,y:0,w:.13,h:.145,titre:'OXYGEN',rayons:[['NORMAL',1],['100 %',0],['EMER',-1]].map(([t,k])=>({t,x:.405,y:ox,ang:Math.PI/2+k*D,h:.0026}))}]},
 {nom:'CONSOLE_HAUT',piece:'CONSOLE_1',frame:HAUT,x0:-.11,y0:-.22,w:.22,h:.44,W:1024,H:2048,instances,plaques:[
  {x:0,y:h(.905,.374),w:.15,h:.215,titre:'JACKS',c:S,autour:[A('HEADSET',-.03,h(.907,.425),'bas',.003,S),A('MIC',.03,h(.907,.425),'bas',.003,S),A('VOL',-.03,h(.89,.302),'bas',.003,S),A('LAMP',.03,h(.89,.302),'bas',.003,S)]},
  {x:0,y:h(.874,.151),w:.15,h:.215,titre:'SPEAKER'}]}]};
