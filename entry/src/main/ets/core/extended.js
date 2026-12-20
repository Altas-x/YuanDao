import { chart, pillars, signs, signOf, format, forecast, today, shift, draw, dice } from './engine.js'
import lunar from './lunar.js'
import db from './readings.js'
const modes=['亲密','家人','朋友','合作']
const wrap=x=>(x%360+360)%360
export function midpoint(a,b){return wrap(a+(wrap(b-a+180)-180)/2)}
const tags=['Sun','Moon','Merc','Venu','Mars','Jupi','Satu','Uran','Nept','Plut']
export function scenes(a,b,mode){
  const group=db.pairs[modes[mode]]
  const rev=!group[a+b]
  const ids=group[a+b]||group[b+a]||[]
  const names=rev?['对方','我']:['我','对方']
  const say=turns=>turns.map(([id,line])=>names[id]+'  ·  '+line).join('\n')
  return ids.flatMap(id=>{
    const [title,...cases]=db.scenes[id]
    return cases.map(([first,next,hint],idx)=>({title:title+'  /  '+(idx+1),first:say(first),next:say(next),hint}))
  })
}
export function compare(a,b,p,q,mode){
  const asp=a.points.map((v,i)=>midpoint(v,b.points[i])), tally={}, lessons=[]
  const rows=tags.map((key,i)=>{
    const house=(signOf(asp[i])-signOf(asp[10])+12)%12+1
    const id='C7-'+key+'-H'+house, label=db.labels[id], lesson=db.lesson[id]
    tally[label.theme]=(tally[label.theme]||0)+label.strength
    if(lesson)lessons.push({title:a.names[i]+'  ·  '+lesson.title,body:lesson.pressure+'\n\n'+lesson.advice[mode]})
    return {star:a.names[i],value:format(asp[i]),house,tag:label.label||label.focus||db.main[label.theme]?.word||"观察互动"}
  })
  const head=Object.keys(tally).sort((x,y)=>tally[y]-tally[x])[0]
  const [left,right]=[pillars(p).four,pillars(q).four], name=['年','月','日','时']
  const masters=[left,right].map((x,i)=>[i?q.name:p.name,x[2][0]+'日主',...db.dayMaster[modes[mode]][x[2][0]]].join('  ·  '))
  const matches=[]
  left.forEach((x,i)=>right.forEach((y,j)=>{
    const s=db.stemRules[x[0]+y[0]]||[], t=db.branchRules[x[1]+y[1]]||[]
    if(s.length+t.length)matches.push(name[i]+x+'  ×  '+name[j]+y+'     '+s.concat(t).join('、'))
  }))
  return {rows,lessons,theme:db.main[head]?.title||rows[0].tag,masters,matches,dialogues:scenes(p.type,q.type,mode)}
}
export function periods(p,sex){
  const [y,m,d]=p.day.split('-').map(Number),[h,t]=p.time.split(':').map(Number)
  const ec=lunar.Solar.fromYmdHms(y,m,d,h,t,0).getLunar().getEightChar()
  const grid=['ShiShenGan','HideGan','ShiShenZhi','DiShi','XunKong'].map(suffix=>['Year','Month','Day','Time'].map(col=>{
    const v=ec['get'+col+suffix]()
    return Array.isArray(v)?v.join('\n'):v
  }))
  const yun=ec.getYun(sex)
  const start=yun.getStartYear()+' 年 '+yun.getStartMonth()+' 月 '+yun.getStartDay()+' 天起运'
  const decades=yun.getDaYun(10).slice(1).map(item=>({label:item.getGanZhi(),year:item.getStartYear(),end:item.getEndYear(),
    years:item.getLiuNian().map(l=>l.getYear()+'  '+l.getGanZhi())}))
  return {grid,start,decades}
}
const values=['直率、行动快，遇到好奇的事愿意主动尝试。','重视安稳和真实的感受，习惯一点点积累。','乐于交流，习惯从多种角度寻找新的线索。','在意安全感和熟悉的关系，能留意到细微变化。','看重真诚的表达，也希望自己的付出被看见。','善于整理线索，倾向于通过行动照顾别人。','重视公平和对话，擅长在不同意见中寻找共识。','在意信任，愿意花时间深入了解关心的事情。','喜欢探索，新的体验能让你重新充满好奇。','在意承诺，习惯把长远目标分成可执行的小事。','珍惜独立空间，对不寻常的想法有好奇心。','对气氛和感受很敏锐，想象力常常带来灵感。']
const task=['开始前给自己一分钟，听听另一种选择。','试试对一件小事换个做法。','把想做的事写下来，只留今天最想完成的一件。','在照顾他人之前，问问自己需要什么。','主动说出希望得到的反馈。','先完成可用的一版，再补细节。','先确定自己的偏好，再听别人的意见。','用一句具体的问题确认自己的猜想。','给下次出发留出一个明确的时间。','把休息也写进今天的计划。','向亲近的人解释一次自己独处的需要。','把脑海里的画面写成一句话。']
export function zodiac(i){
  return {title:signs[i]+'座',element:['火','土','风','水'][i%4]+'象  ·  '+['基本','固定','变动'][i%3]+'星座',
    ruler:['火星','金星','水星','月亮','太阳','水星','金星','冥王星','木星','土星','天王星','海王星'][i],
    profile:values[i],tip:task[i]}
}
export function reply(p,question,tool,detail){
  const c=chart(p), moon=signOf(c.points[1]), day=shift(today(),/下周/.test(question)?7:/明天/.test(question)?1:0)
  const luck=forecast(c,day)
  const category=[/朋友|社交|人际|同事|相处/,/喜欢|爱|感情|对象|恋|桃花|关系|伴侣/,/工作|学|职|事业|考|任务/,/财富|钱|消费|收入|财运/,/情绪|压力|焦虑|烦|累|心情/].findIndex(r=>r.test(question))
  let text='太阳'+signs[c.sign]+'座，月亮'+signs[moon]+'座。'+values[c.sign]
  if(tool===1) {
    const f=pillars(p).four
    text=f.join('  ')+'。以日干「'+f[2][0]+'」看相处方式，'+db.dayMaster[modes[[2,0,3,3,1][category]??2]][f[2][0]].slice(0,2).join('，')+'。'
  }else if(tool===2) {
    const card=draw(1)[0]
    text='抽到「'+card.title+'」。'+card.text.slice(0,246)
  }else if(tool===3) text=dice().map(d=>d.title+' · '+d.text.slice(0,64)).join('\n')
  const prompt=[
    ['愿意直接表达想法，也肯给你独处空间的人，可能会让你更自在。','能耐心听你说完、愿意一起做小事的人，值得多相处。','适合多接触喜欢交流新鲜事、也接受不同意见的朋友。','留意那些记得你的感受、相处时不用一直解释自己的人。'][moon%4],
    '把想靠近对方的心情说得具体一些。比如邀请对方一起散步，然后留出时间听对方的选择。',
    '先选一件能在二十分钟内完成的小事。做完后写下最大的阻碍，再决定下一步。',
    '把下周确定要花的钱和可选开支分开列出。遇到一时心动的东西，隔一天再决定。',
    '给现在的感受取一个名字。想一想此刻更需要有人听你说，还是需要一点独处的时间？'
  ][category]||task[c.sign]
  return text+'\n\n'+prompt+(detail?'\n\n'+day+'  ·  '+luck.phase+'  ·  月亮在'+luck.moon+'\n'+luck.tip+'\n\n换个角度想想，'+(['这段友谊里，哪件小事让你觉得很放松？','这段关系里，哪些期待还没有说出口？','什么样的进展能让你感到满足？','最近哪次消费让你觉得很值得？','今天什么时候觉得轻松了一些？'][category]||'此刻最希望改变的一件事是什么？'):'')
}
