const fs = require('fs')
const b=fs.readFileSync(process.argv[2] || 'AndroidManifest.xml'), u=i=>b.readUInt32LE(i), s=i=>b.readUInt16LE(i)
let pool=[], counts={}, info={}
for(let p=8;p<b.length;p+=u(p+4)){
 if(s(p)===1){
  for(let i=0;i<u(p+8);i++){
   let off=p+u(p+20)+u(p+s(p+2)+4*i)
   if(u(p+16)&256){
    if(b[off++]&128)off++;
    let n=b[off++];if(n&128)n=(n&127)*256+b[off++]
    pool.push(b.toString('utf8',off,off+n))
   }else{
    let n=s(off);off+=2;if(n&32768){n=(n&32767)*65536+s(off);off+=2}
    pool.push(b.toString('utf16le',off,off+n*2))
   }
  }
 }
 if(s(p)===258) {
  let k=pool[u(p+20)];counts[k]=(counts[k]||0)+1
  if(['manifest','uses-sdk','application'].includes(k)){
   for(let i=0;i<s(p+28);i++){
    let j=p+16+s(p+24)+i*s(p+26);let key=pool[u(j+4)]
    if(/^(package|versionCode|versionName|name|minSdkVersion|targetSdkVersion)$/.test(key))info[key]=b[j+15]===3?pool[u(j+16)]:u(j+16)
   }
  }
 }
}
console.log(info,counts)
