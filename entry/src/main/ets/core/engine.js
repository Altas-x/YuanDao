import * as sky from './astronomy.js'
import lunar from './lunar.js'
import data from './catalog.js'

export const signs = '白羊 金牛 双子 巨蟹 狮子 处女 天秤 天蝎 射手 摩羯 水瓶 双鱼'.split(' ')
export const planets = '太阳 月亮 水星 金星 火星 木星 土星 天王星 海王星 冥王星 北交点 南交点'.split(' ')
const bodies = 'Sun Moon Mercury Venus Mars Jupiter Saturn Uranus Neptune Pluto'.split(' ')
const deg = Math.PI / 180
const wrap = a => ((a % 360) + 360) % 360
const separation = (a,b) => Math.abs(wrap(a-b+180)-180)
const two = n => String(n).padStart(2,'0')
const dayMs = 86400000
export function today() { return new Date(Date.now()+8*3600000).toISOString().slice(0,10) }
export function shift(day,n) {return new Date(Date.parse(day+'T12:00:00+08:00')+n*dayMs).toISOString().slice(0,10)}
function position(body,d) {return wrap(sky.Ecliptic(sky.GeoVector(body,d,true)).elon)}
export function signOf(a) {return Math.floor(wrap(a)/30)}
export function format(a) {
  const min=Math.floor(wrap(a)*60)
  return signs[signOf(a)]+'座  '+two(Math.floor(min/60)%30)+'°'+two(min%60)+'′'
}
export function cities(part) {return data.cities.filter(c=>c[0].includes(part.trim())).map(c=>c[0]).slice(0,10)}
export function chart(p) {
  const d=new Date(p.day+'T'+p.time+':00+08:00')
  const city=data.cities.find(c=>c[0]===p.city)
  if (!city || isNaN(+d)) throw Error('出生资料无效')
  const angle=(sky.SiderealTime(d)*15+city[2])*deg
  const ob=(23.439291-0.0130042*((+d-Date.UTC(2000,0,1,12))/dayMs/36525))*deg
  const asc=wrap(Math.atan2(Math.cos(angle), -Math.sin(angle)*Math.cos(ob)-Math.tan(city[1]*deg)*Math.sin(ob))/deg)
  const mc=wrap(Math.atan2(Math.sin(angle),Math.cos(angle)*Math.cos(ob))/deg)
  const longs=bodies.map(b=>position(b,d))
  const points=longs.concat([asc,mc])
  const houses=points.map(a=>1+(signOf(a)-signOf(asc)+12)%12)
  const names=planets.slice(0,10).concat(['上升','天顶'])
  const aspects=[]
  for (let i=0;i<10;i++) for(let j=i+1;j<10;j++){
    const angle=separation(longs[i],longs[j])
    for(const [exact,word] of [[0,'合'],[60,'六合'],[90,'刑'],[120,'拱'],[180,'冲']]) {
      if(Math.abs(angle-exact)<=5)aspects.push({i,j,word,orb:Math.abs(angle-exact)})
    }
  }
  aspects.sort((a,b)=>a.orb-b.orb)
  return {points,names,houses,aspects,sign:signOf(longs[0]),lat:city[1],lon:city[2]}
}
function solar(day,time) {
  const [y,m,d]=day.split('-').map(Number)
  const [h,min]=time.split(':').map(Number)
  return lunar.Solar.fromYmdHms(y,m,d,h,min,0)
}
export function pillars(p) {
  const l=solar(p.day,p.time).getLunar(), ec=l.getEightChar()
  const four=[ec.getYear(),ec.getMonth(),ec.getDay(),ec.getTime()]
  const elements=[ec.getYearWuXing(),ec.getMonthWuXing(),ec.getDayWuXing(),ec.getTimeWuXing()]
  const sound=[ec.getYearNaYin(),ec.getMonthNaYin(),ec.getDayNaYin(),ec.getTimeNaYin()]
  return {four,elements,sound,lunar:l.toString(),zodiac:l.getYearShengXiaoExact(),counts:[...'木火土金水'].map(x=>elements.join('').split(x).length-1)}
}
const thoughts=[
  ['先写下来，再说出口','把没说完的话写在纸上，留到心情平静时再读一遍。'],
  ['去熟悉的地方走走','走一条平时没走过的小路，给自己带回一个新发现。'],
  ['适合把想法变成行动','给一直想做的事情留出十五分钟，只完成第一步。'],
  ['给关系一点回音','挑一张珍藏的照片发给朋友，聊聊那天你最喜欢的片刻。'],
  ['把时间留给自己','关掉一会儿提醒，挑一首喜欢的歌，从头听到尾。'],
  ['今天宜做减法','收起桌面上暂时用不到的东西，给手边的工作腾出空间。'],
  ['可以试试新节奏','换一家早餐店，或重新安排一天里最喜欢的那段时间。'],
  ['认真听一个故事','和身边的人聊天时，多问一句后来呢，听听对方的感受。']
]
// 娱乐指数只取本地行星夹角的周期函数，非原产品模型。
export function forecast(c,day) {
  const d=new Date(day+'T12:00:00+08:00'), moon=position('Moon',d), sun=position('Sun',d)
  const a=wrap(moon-c.points[0]), b=wrap(sun-c.points[1])
  const scores=[3,2,5,0].map((ix,i)=>Math.round(76+13*Math.cos((a-c.points[ix]+i*54)*deg)+9*Math.sin((b+i*82)*deg)))
  const index=Math.floor(wrap(moon+c.points[0]+2*sun)/45)
  const phase=wrap(moon-sun)
  return {day,score:Math.round(scores.reduce((v,w)=>v+w,0)/4),scores,
    title:thoughts[index][0],tip:thoughts[index][1],lucky:Math.floor(a/60),number:Math.floor(b/36),
    phase:['新月','蛾眉月','上弦月','盈凸月','满月','亏凸月','下弦月','残月'][Math.round(phase/45)%8],
    elongation:phase,light:Math.round((1-Math.cos(phase*deg))*50),moon:signs[signOf(moon)]+'座'}
}
export function calendar(day) {
  const l=solar(day,'12:00').getLunar()
  const key=day.slice(5).replace('-','')
  const rec=data.calendar[key]||data.calendar['0228']
  return {date:l.toString(),term:l.getJieQi(),gan:l.getDayInGanZhi(),suit:rec.suit,avoid:rec.unSuit,
    motto:rec.motto,author:rec.author,opus:rec.opus||'',name:rec.name+'  '+rec.num+' 日'}
}
export function pairing(a,b,p,q,rel) {
  const key=signs[a.sign]+'|'+signs[b.sign]
  const title=data.pairs[key][['intimate','family','friend','work'][rel]]
  const mode=['亲密','家人','朋友','合作'][rel]
  const texts=[]
  if(p.type&&q.type) ['精力来源','获取信息','判断决策','生活方式'].forEach((d,i)=>{
    const r=data.social.find(t=>t[0]===mode&&t[1]===d&&t[2]===p.type[i]&&t[3]===q.type[i])
    if(r)texts.push({title:r[4],detail:r[5],question:r[6]})
  })
  const details=[0,1,2,3,4].map((v,i)=>{
    const gap=separation(a.points[v],b.points[v])
    return planets[i]+' · '+signs[signOf(a.points[v])]+' / '+signs[signOf(b.points[v])]+'   '+gap.toFixed(1)+'°'
  })
  return {title,texts,details}
}
export function draw(n) {
  let stack=Array.from({length:78},(_,i)=>i)
  return Array.from({length:n},()=>{
    const id=stack.splice(Math.floor(Math.random()*stack.length),1)[0]
    const t=data.cards[id],down=Math.random()<0.5
    return {id,down,title:t.name+' · '+(down?'逆位':'正位'),tags:id===21?'完成、圆满、整合':t.keywords.trim(),text:(down?t.back:t.front).trim()}
  })
}
export function dice() {
  return data.dice.map((set,i)=>{
    const j=Math.floor(Math.random()*12)
    return {title:[planets[j],signs[j]+'座','第 '+(j+1)+' 宫'][i],text:set[j]}
  })
}
