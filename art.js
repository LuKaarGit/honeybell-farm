const fs=require('fs'), z=require('zlib')
let w,h,buf,seed=719
function start(W,H){w=W;h=H;buf=Buffer.alloc((4*w+1)*h)}
function save(name){
 const int=n=>{let a=Buffer.alloc(4);a.writeUInt32BE(n);return a}
 function chunk(k,b){let a=Buffer.concat([Buffer.from(k),b]);return Buffer.concat([int(b.length),a,int(z.crc32(a))])}
 fs.writeFileSync(name+'.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([int(w),int(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',z.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
}
const rand=()=> (seed=seed*16807%2147483647)/2147483647,R=n=>Math.floor(rand()*n),pick=a=>a[R(a.length)]
function p(x,y,c){x=Math.round(x);y=Math.round(y);if(x>=0&&x<w&&y>=0&&y<h)buf.writeUInt32BE(parseInt(c+'ff',16),1+4*x+y*(4*w+1))}
function b(x,y,W,H,c){for(let j=0;j<H;j++)for(let i=0;i<W;i++)p(x+i,y+j,c)}
function e(x,y,a,d,c){for(let j=-d;j<=d;j++){let q=Math.round(a*Math.sqrt(1-j*j/d/d));b(x-q,y+j,2*q+1,1,c)}}
const ink='563240',wood='ae5d39',light='ecaa59',cream='fff0ba',dark='733b32',leaf='26624b'
function box(x,y,W,H,c,t=ink){b(x,y,W,H,t);b(x+1,y+1,W-2,H-2,c)}
function plank(x,y,W,H){box(x,y,W,H,wood);b(x+1,y+1,W-2,2,light);b(x+2,y+3,W-4,1,'d58542');p(x+2,y+2,dark);p(x+W-3,y+2,dark)}
start(480,270)
b(0,0,w,h,'9bce5c')
for(let i=0;i<1500;i++)e(R(w),R(h),R(13)+1,R(6)+1,pick(['a7d65c','90c95a','a4d45f','97cf57']))
for(let i=0;i<3300;i++){
 let x=R(w),y=R(h),c=pick(['79b751','bcdc62','cde96e','82be53'])
 b(x,y,R(3)+1,1,c);if(R(4)==0){p(x-1,y-1,c);b(x+1,y-2,1,2,c);p(x+3,y-1,c)}
}
for(let y=0;y<h;y++)for(let x=0;x<w;x++){
 let d=Math.min(Math.hypot(x-112,Math.max(0,y-116)),Math.abs(y-120-3*Math.sin(x/32))+Math.max(0,84-x,x-411),Math.abs(x-237-5*Math.sin(y/21))+Math.max(0,125-y),Math.hypot((x-358)*.36,(y-112)*.6)-9)+rand()*4
 if(d<17)p(x,y,d>15?'c6cc64':d>13?'e6c16c':pick(['f5d486','f5d486','f8d98c','f5d486']))
}
for(let i=0;i<260;i++){let x=R(w),y=R(h);if(buf[1+4*x+y*(4*w+1)]==245)b(x,y,R(3)+1,1,pick(['dfa960','ffe69b']))}
function flower(x,y,c){
 b(x,y,1,5,'44854a');b(x-2,y+2,2,1,'4d9847');p(x+1,y+3,'428550')
 b(x-2,y,5,2,c);b(x-1,y-1,3,4,c);b(x,y,1,2,'ffad2c')
}
for(let i=0;i<65;i++){let x=R(w),y=R(h);if(y<138&&x>60&&x<427||x>211&&x<265)continue
 for(let j=0;j<4;j++)flower(x+R(17),y+R(12),pick(['fffadb','ff8893','ffdc44','fffadb']))}
function foliage(x,y,s,pal){
 let [a,c,d,f,g]=pal.split(' ')
 let lumps=[]
 for(let j=0;j<17;j++){let t=j*6.28/17;lumps.push([x+Math.round(Math.cos(t)*s*.72),y+Math.round(Math.sin(t)*s*.56),Math.ceil(s*(.28+rand()*.18))])}
 for(let [u,v,r] of lumps)e(u,v,r,r,a)
 e(x,y,s*.85|0,s*.76|0,c)
 for(let [u,v,r] of lumps)e(u,v-1,r-1,r-1,c)
 for(let j=0;j<70;j++){
 let t=rand()*6.28,r=Math.sqrt(rand())*s*.81,u=x+Math.cos(t)*r,v=y+Math.sin(t)*r*.78
 let col=v>y+s*.35?c:v>y-s*.15?d:f
 e(u,v,Math.ceil(s*.19),Math.ceil(s*.15),col)
 }
 for(let j=0;j<s*4;j++){
 let t=rand()*6.28,r=Math.sqrt(rand())*s*.89,u=x+Math.cos(t)*r,v=y+Math.sin(t)*r*.78
 let col=v>y+s*.2?pick([d,c]):v>y-s*.3?pick([f,d]):pick([g,f])
 b(u,v,3,2,col);b(u+2,v-1,2,2,col);p(u-1,v+2,col)
 }
}
function tree(x,y,s,pink=false){
 e(x,y,s,6,'69a449');box(x-6,y-34,13,35,wood);b(x-4,y-15,3,14,light);b(x+2,y-18,4,17,dark)
 for(let j=0;j<5;j++)b(x-5-j,y-5+j,3,2,dark)
 foliage(x,y-s-10,s,pink?'874254 ca5470 f17a87 ffaaa0 ffd4b1':pick(['235447 29744a 409348 79bb40 b8db4e','21544a 256953 308954 57ac4d 99ce50']))
}
for(let j=0;j<2;j++)for(let x=0;x<520;x+=32+R(14))tree(x,35+j*25+R(9),27,R(7)==0)
function fence(x,y,n){
 for(let i=0;i<n;i++)plank(x+20*i,y-10,22,7)
 for(let i=0;i<=n;i++){let u=x+i*20;e(u,y+1,5,2,'659943');plank(u-3,y-15,7,17);b(u-1,y-10,2,9,'d98a48')}
}
fence(29,94,7);fence(149,94,5);fence(254,94,9)
function house(x,y,shop){
 e(x,y,61,9,'77a94b')
 box(x-48,y-51,97,52,'f7c67c')
 for(let j=1;j<7;j++)b(x-47,y-j*7,95,1,'db9456')
 for(let u of [-47,-18,13,42])plank(x+u,y-47,6,47)
 plank(x-48,y-6,97,7)
 box(x-13,y-32,27,33,dark)
 for(let j=-10;j<10;j+=5)b(x+j,y-29,4,27,wood)
 box(x-8,y-26,17,13,'ffcf5a');b(x,y-25,1,11,dark);b(x-7,y-20,15,1,dark);b(x+6,y-10,3,3,'ffdf73')
 plank(x-16,y-1,33,6);plank(x-19,y+4,39,6)
 for(let u of [-32,32]){
 box(x+u-10,y-31,21,20,dark);box(x+u-8,y-29,17,16,'548496',cream)
 for(let k=0;k<2;k++)b(x+u-7+k*8,y-23,6,8,'a7dcd0')
 b(x+u-1,y-29,2,16,cream);b(x+u-8,y-23,16,2,cream)
 plank(x+u-12,y-13,25,7)
 for(let k=-8;k<=8;k+=4)flower(x+u+k,y-17+R(3),pick(['ff6474','fff8cc']))
 }
 box(x+24,y-84,12,28,wood);plank(x+22,y-86,16,6)
 let colors=shop?['234656','246070','338882','55b59b']:['782d3c','af3940','d84e37','fc8149']
 for(let j=0;j<6;j++){
 let r=42+3*j,v=y-77+6*j
 box(x-r,v,2*r+1,11,colors[1])
 for(let i=-r+1;i<r;i+=9){
 let a=Math.min(8,r-i)
 b(x+i,v+1,a,7,colors[2]);b(x+i,v+1,a,2,colors[3]);b(x+i,v+8,a,1,colors[0])
 }
 }
 plank(x-45,y-80,91,6)
 if(shop){
 for(let i=0;i<13;i++){let u=x-52+i*8,c=i%2?'ffdb88':'f16b45'
 b(u,y-41,8,13,c);e(u+4,y-28,4,3,i%2?'fff2bb':'d74c42');b(u,y-32,8,3,i%2?'fff2bb':'ff9560')}
 plank(x-25,y-62,51,19);box(x-22,y-59,45,13,'fff0b5',dark)
 }else{
 for(let j=0;j<24;j++){let r=j+2;b(x-r,y-74+j,2*r,2,ink);b(x-r+2,y-74+j,2*r-4,2,light)}
 for(let r of [11,9,7])e(x,y-56,r,r,r==11?ink:r==9?cream:'5da4a5')
 b(x-7,y-57,15,2,cream);b(x-1,y-63,2,15,cream)
 }
}
house(112,95,false);house(358,95,true)
for(let x of [16,202,276,454])tree(x,101,27,x==202||x==454)
for(let y=153;y<320;y+=54)tree(8,y,30,y==207)
fence(44,151,1);fence(84,151,6);fence(44,235,8)
for(let y=0;y<4;y++)for(let x=0;x<7;x++){
 let u=65+x*20,v=152+y*20
 b(u,v,20,20,'935033');b(u+1,v,18,18,'c47b42');b(u,v+2,20,14,'c47b42')
 b(u+2,v,16,1,'e79951')
 for(let j=0;j<14;j++)b(u+2+R(15),v+2+R(14),2,1,pick(['ab5d37','df934b']))
}
for(let i=0;i<4;i++){let x=298+i*40;plank(x-17,146,35,16)
 for(let j=0;j<12;j++)e(x-12+j%4*8,144-Math.floor(j/4)*4,4,4,pick(i%2?['f4ae34','ffe055']:['c63b47','ff6251']))
 plank(x-17,146,35,6)}
for(let j=0;j<5;j++){
 let c=['699545','925437','d19351','ffe291','69dcca'][j]
 for(let y=164;y<270;y++)for(let x=291;x<480;x++)
 if(Math.hypot((x-410)/1.5,y-253)+4*Math.sin(x/17)+4*Math.cos(y/10)<74-j*2)p(x,y,c)
}
for(let i=0;i<95;i++){let x=R(w),y=R(h);if(buf[1+4*x+y*(4*w+1)]===105&&y>190&&x>320)b(x,y,R(7)+3,1,'a8f4dc')}
for(let [x,y] of [[365,224],[376,219],[431,244],[403,205],[351,251]]){e(x,y,7,4,'278a79');e(x,y-1,7,3,'83bd48');if(x%2)flower(x,y-5,'ff98ad')}
for(let j=0;j<6;j++)plank(273,207+j*6,67,8)
for(let u of [282,334])for(let v of [207,241])plank(u,v-7,6,12)
tree(468,186,27);tree(289,284,29,true)
save('meadow')

start(160,384)
for(let i=0;i<4;i++)for(let j=0;j<4;j++){
 let x=i*24+12,y=j*24+22
 let hair=['88422a','342a40','b1442b','e6dfc1'][i],skin=['ffbd85','c77e56','ffbd85','f3aa71'][i],shirt=['368baa','e34e57','704885','389467'][i]
 for(let k of [-1,1])box(x+k*3-2,y-4-(j==1&&k==-1||j==3&&k==1?2:0),5,5,dark)
 if(j==2)y--
 box(x-6,y-11,13,9,shirt)
 b(x-4,y-9,2,6,cream);b(x+3,y-9,2,6,cream)
 for(let k of [-1,1])box(x+k*6-2,y-8,5,5,skin)
 box(x-7,y-18,15,11,hair);b(x-5,y-15,11,7,skin)
 for(let k of [-1,1]){b(x+k*3,y-13,1,3,ink);b(x+k*4-1,y-10,2,1,'ed775c')}
 b(x-7,y-17,5,5,hair);b(x+5,y-16,2,5,hair)
 e(x,y-17,8,4,ink);e(x,y-17,7,3,hair)
 if(i==0||i==3){
 box(x-6,y-21,13,6,i?shirt:'ffcf61');b(x-5,y-17,11,2,'cb4736')
 box(x-10,y-16,21,3,i?shirt:light)
 }else flower(x+5,y-18,cream)
 if(i==3)b(x-4,y-10,9,2,hair)
}
for(let i=0;i<3;i++)for(let j=0;j<3;j++){
 let x=106+i*20,y=8+j*20
 if(j==2){
 e(x,y+2,6,6,ink);e(x,y+2,5,5,['f34760','ffa42c','9455bc'][i])
 b(x-3,y,3,2,['ffa18c','ffe25d','e895ef'][i]);b(x,y+7,1,2,cream)
 if(i==1){b(x-3,y+4,7,1,wood);b(x-1,y+7,3,2,'ff932d')}
 }
 for(let k of [-1,1]){
 let u=x+k*(j?4:2),v=y+(j==2?-4:2)
 e(u,v,j?4:3,j?3:2,leaf);e(u,v-1,j?3:2,j?2:1,'75c039');b(u-1,v-2,2,1,'c7ec52')
 b(x,v,1,4,leaf)
 if(j)e(x,v-3,2,3,'479434')
 }
}
box(101,68,12,10,'51accc');box(103,65,8,5,'b9eeed');b(102,69,10,3,'84d6e1')
for(let k=0;k<6;k++)b(112+k,73-k,2,4,'327b99')
box(122,70,12,8,light);for(let k=0;k<3;k++)e(125+k*3,70,2,2,'f4534b')
for(let j=0;j<4;j++){
 for(let dir=1;dir<=3;dir++){
  for(let yy=0;yy<24;yy++)for(let xx=0;xx<24;xx++){
   const src=1+(24*j+yy)*(4*w+1)+4*xx
   buf.copy(buf,src+96*dir*(4*w+1),src,src+4)
  }
  let y=dir*96+24*j+22-(j==2?1:0)
  if(dir==1){
   b(6,y-13,13,6,'88422a');b(7,y-8,11,2,dark)
   for(let u of [7,10,15])b(u,y-13,2,4,wood)
  }else{
   let right=dir==2
   b(right?6:11,y-13,8,6,'88422a')
   b(right?12:10,y-12,3,3,'ffbd85')
   b(right?12:9,y-8,4,5,'368baa')
  }
 }
}
save('sprites')

