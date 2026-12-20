import { Moon } from './Moon'
import { uiMaterial, curves, window } from '@kit.ArkUI'
import { fileIo as fs } from '@kit.CoreFileKit'
import * as X from '../core/extended'
import * as E from '../core/engine'
import { TAROT, SIGNS } from '../core/Art'
import { Wheel } from './Wheel'
import { INK, SOFT, TEAL, LILAC, BLUE, COLORS, LABELS, LUCK, FLOWERS, GEMS, FOOD, GEM_ART, FOOD_ART,
  FLOWER_ART, MOODS, FACES, NAV, NAV_ON, NAV_OFF, TOOLS, ICONS, DEFAULTS, CAPTIONS, FIGURES, TYPES, GROUPS, DEMO, QUIZ, TRAITS,
  result, GUIDES, GUIDE_TO, DETAILS, Note, Vault } from '../core/Content'

@Styles function panel() {
  .width('100%').padding(16).borderRadius(24)
  .linearGradient({ angle: 142, colors: [['#F9FFFFFF',0],['#CFFFFFFF',1]] })
  .border({ color:'#F6FFFFFF',width:1 })
  .shadow({ radius:16, color:'#0B396A8C', offsetY:5 })
}
@Extend(Text) function headline(size: number = 18) {
  .fontSize(size).fontWeight(FontWeight.Bold).fontColor(INK)
}
@Extend(Text) function copyText(size: number = 14) {
  .fontColor(SOFT).fontSize(size).lineHeight(size+8)
}
@Extend(Text) function accent(tint:string=TEAL) {
  .fontSize(13).fontColor(tint).fontWeight(FontWeight.Medium)
}

@Entry
@Component
struct Index {
  private path: string = ''
  private canSave:boolean=true
  private tabs: TabsController = new TabsController()
  private detailScroll: Scroller = new Scroller()
  private glass: uiMaterial.ImmersiveMaterial = new uiMaterial.ImmersiveMaterial({
    style:uiMaterial.ImmersiveStyle.THIN, interactive:true, applyShadow:true, lightEffect:{ color:'#99D9FAFF' }
  })
  private quiet: uiMaterial.ImmersiveMaterial = new uiMaterial.ImmersiveMaterial({interactive:false,lightEffect:null})
  @State gleamX: number = 0
  @State gleamY: number = 0
  @State pressed: boolean = false
  @State top: number = 38
  @State tab: number = 0
  @State route: string = ''
  private stack: string[] = []
  @State people: E.Person[] = [DEMO]
  @State person: E.Person = DEMO
  @State sky: E.Sky = E.chart(DEMO)
  @State day: string = E.today()
  @State luck: E.Fortune = E.forecast(this.sky,this.day)
  @State dateInfo: E.CalendarInfo = E.calendar(this.day)
  @State trend: E.Fortune[] = []
  @State bz: E.Columns = E.pillars(DEMO)
  @State notes: Note[] = []
  @State checks: string[] = []
  @State likes: number[] = []
  @State motion:boolean = true
  @State supported: boolean = false
  @State transit: boolean = false
  @State transitSky: E.Sky = this.sky
  @State planet: number = 0
  @State mood: number = 0
  @State writing: string = ''
  @State query: string = ''
  @State topic: string = ''
  @State mode: number = 0
  @State cards: E.Drawn[] = []
  @State dice: E.Die[] = []
  @State viewing: number = 0
  @State spins: number = 0
  @State answers: number[] = []
  @State guide: number = 0
  @State selected?: Note = undefined
  @State editId: number = -1
  @State nickname: string = ''
  @State birthday: string = DEMO.day
  @State clock: string = DEMO.time
  @State city: string = DEMO.city
  @State cityInput: string = ''
  @State personality: string = ''
  @State other?: E.Person = undefined
  @State relation: number = 0
  @State pair?: E.Pair = undefined
  @State filter: number = 0
  @State post: string = ''
  @State channel: number = 0

  @State favorites:number[] = DEFAULTS.slice()
  @State theme:number = 0
  @State tray:number[] = [-1,-1,-1,-1,-1,-1,-1,-1,-1]
  @State piece:number = 0
  @State journalText:string = ''
  @State draftText:string = ''
  @State treeText:string = ''
  @State sex:number = 0
  @State decade:number = 0
  @State flow:X.Flow = X.periods(DEMO,0)
  @State viewPair:number = 0
  @State reportPair?:X.Compare = undefined
  @State selectedSign:number = 0
  @State chatMode:number = 0
  @State chatTool:number = 0
  @State longReply:boolean = true
  @State chatInput:string = ''
  @State chatting:boolean = false
  @State promptSet:number = 0
  @State onlineMode:number = 0
  @State inboxMode:number = 0
  private prompts:string[] = ['什么样的朋友适合我？','下周的财富情况如何？','我在恋爱中更在意什么？','如何提高自己的学习效率？','怎么让自己心情轻松一些？','我和同事怎样相处更舒服？','明天的工作怎么安排？','我有哪些隐藏的优点？']
  private pieces:string[] = ['小星','花园','宝石','小屋','风车','小鸟','月亮','太阳']
  private toys:Resource[] = [ICONS[12],FLOWER_ART[1],GEM_ART[2],ICONS[13],ICONS[11],$r('app.media.main_fortune_card_xiaoce'),ICONS[15],FLOWER_ART[4]]
  private palettes:string[] = ['#8FEFF5','#DBC3FF','#FFCECE','#A3F2D7']
  private themes:string[] = ['海盐蓝','星云紫','落樱粉','薄荷绿']
  private historyKinds:string[] = ['','塔罗','星骰','心情','测试','动态','问答','沙盘','树洞','咨询草稿']
  private askLabels:string[] = ['星盘','八字','塔罗','星骰']
  aboutToAppear():void {
    try {
      window.getLastWindow(this.getUIContext().getHostContext()!).then((win:window.Window)=>{
        this.top=Math.max(24,this.getUIContext().px2vp(win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM).topRect.height))
      }).catch(()=>{this.top=38})
    } catch { this.top = 38 }
    this.supported = uiMaterial.isImmersiveMaterialSupported()
    try {
      this.path=this.getUIContext().getHostContext()!.filesDir+'/vault.json'
      const raw=fs.accessSync(this.path)?fs.readTextSync(this.path):''
      if(raw) {
        const v = JSON.parse(raw) as Vault
        this.people = v.people.length ? v.people : [DEMO]
        this.notes = v.notes
        this.checks = v.checks
        this.likes = v.likes
        this.motion = v.motion
        if(v.shortcuts?.length===9 && v.shortcuts.every(i=>i>=0&&i<16))this.favorites=v.shortcuts
        this.theme=v.theme??0
        this.activate(this.people.find(p=>p.id===v.active) ?? this.people[0])
      }
    } catch { this.canSave=false; this.tell('本地数据读取失败，已暂停写入') }
  }
  onPageShow():void {
    if(!this.route && this.day!==E.today()) this.changeDay(E.today())
  }
  persist():void {
    const v:Vault={ people:this.people,active:this.person.id,notes:this.notes,checks:this.checks,likes:this.likes,motion:this.motion,shortcuts:this.favorites,theme:this.theme }
    try {
      if(!this.canSave){this.tell('存储不可用');return}
      const f=fs.openSync(this.path+'.tmp',fs.OpenMode.READ_WRITE|fs.OpenMode.CREATE|fs.OpenMode.TRUNC)
      try {
        fs.writeSync(f.fd,JSON.stringify(v))
        fs.fsyncSync(f.fd)
      } finally { fs.closeSync(f) }
      fs.renameSync(this.path+'.tmp',this.path)
    } catch { this.tell('保存失败，请检查可用空间') }
  }
  tell(message:string):void {
    try {this.getUIContext().getPromptAction().showToast({ message:message, duration:1800, bottom:105 })} catch { console.warn('Unable to show toast') }
  }
  confirm(message:string, ok:()=>void):void {
    this.getUIContext().showAlertDialog({title:'确认删除', message:message,
      primaryButton:{value:'取消', action:()=>{}},
      secondaryButton:{value:'删除',fontColor:'#D6385E',action:ok}})
  }
  animate(work:()=>void):void {
    if(this.motion) this.getUIContext().animateTo({curve:curves.responsiveSpringMotion(0.36,0.84)},work)
    else work()
  }
  activate(p:E.Person):void {
    this.person=p
    this.sky=E.chart(p)
    this.bz=E.pillars(p)
    this.flow=X.periods(p,this.sex)
    this.decade=0
    this.chatting=false;this.chatInput='';this.journalText='';this.treeText='';this.draftText='';this.post='';this.writing=''
    this.tray=[-1,-1,-1,-1,-1,-1,-1,-1,-1]
    this.changeDay(E.today())
    this.planet=0
    this.transit=false
    this.transitSky=this.sky
    this.refreshPair()
  }
  changeDay(day:string):void {
    if(day<'1901-01-01'||day>'2099-12-31') return
    this.day=day
    this.luck=E.forecast(this.sky,this.day)
    this.dateInfo=E.calendar(day)
    if(this.transit) this.switchChart(true)
    if(this.route==='运势') this.week()
  }
  switchChart(useDay:boolean):void {
    const p:E.Person={id:this.person.id,name:this.person.name,day:this.day,time:'12:00',city:this.person.city,type:''}
    this.transitSky=useDay?E.chart(p):this.sky
    this.transit=useDay
    this.planet=0
  }
  week():void {
    this.trend=[-3,-2,-1,0,1,2,3].map(n=>E.forecast(this.sky,E.shift(this.day,n)))
  }
  refreshPair():void {
    this.other = this.people.find(p=>p.id!==this.person.id && p.id===this.other?.id) ?? this.people.find(p=>p.id!==this.person.id)
    this.reportPair=this.other?X.compare(this.sky,E.chart(this.other),this.person,this.other,this.relation):undefined
    this.pair=this.other ? E.pairing(this.sky,E.chart(this.other),this.person,this.other,this.relation) : undefined
  }
  add(kind:string,title:string,body:string,icon:number=0):void {
    const entry:Note={id:Date.now(), owner:this.person.id,kind:kind,title:title,body:body,day:E.today(),icon:icon}
    this.notes=[entry,...this.notes]
    this.persist()
  }
  personal(kind:string=''):Note[] {
    return this.notes.filter(n=>n.owner===this.person.id&&(!kind||n.kind===kind))
  }
  push(page:string):void {
    if(this.route===page) return
    if(this.stack[this.stack.length-1]===page){this.pop();return}
    if(page==='运势') this.week()
    if(page==='星盘') {this.transit=false;this.planet=0;this.transitSky=this.sky}
    if(page==='合盘') {this.viewPair=0;this.refreshPair()}
    if(page==='星座') this.selectedSign=this.sky.sign
    if(page==='搜索') this.query=''
    if(page==='心情日记') this.writing=''
    if(page==='塔罗'||page==='星骰') {
      this.cards=[]; this.dice=[]; this.viewing=0; this.mode=0
      if(this.tab!==2||this.route) this.topic=''
    }
    if(page==='人格测试') this.answers=[]
    if(page==='全部记录') this.filter=0
    if(this.route) this.stack.push(this.route)
    this.showPage(page)
  }
  showPage(page:string):void {
    this.getUIContext().getFocusController().clearFocus()
    this.animate(()=>{this.route=page})
    if(this.detailScroll.currentOffset()) this.detailScroll.scrollEdge(Edge.Top)
  }
  pop():void {
    this.showPage(this.stack.pop() ?? '')
    if(this.route==='合盘') this.refreshPair()
    if(this.route==='运势') this.week()
  }
  onBackPress():boolean {
    if(this.route){this.pop();return true}
    if(this.tab!==0){this.tabs.changeIndex(0);return true}
    return false
  }
  editor(p?:E.Person):void {
    this.editId=p?.id??-1
    this.nickname=p?.name??''
    this.birthday=p?.day??DEMO.day
    this.clock=p?.time??DEMO.time
    this.city=p?.city??DEMO.city
    this.cityInput=''
    this.personality=p?.type??''
    this.push('编辑档案')
  }
  savePerson():void {
    if(!this.nickname.trim()){this.tell('请填写昵称');return}
    const p:E.Person={id:this.editId===-1?Date.now():this.editId,name:this.nickname.trim(),day:this.birthday,
      time:this.clock,city:this.city,type:this.personality}
    const partner=this.stack.includes('合盘')&&p.id!==this.person.id
    this.people=this.editId===-1?[...this.people,p]:this.people.map(x=>x.id===p.id?p:x)
    if(partner){this.other=p;this.refreshPair()}
    else if(this.editId===-1||this.person.id===p.id) this.activate(p)
    this.persist()
    this.pop()
    this.tell('已保存档案')
  }
  deletePerson(p:E.Person):void {
    this.confirm('同时移除「'+p.name+'」的日记、动态与解读记录。',()=>{
      this.people=this.people.filter(x=>x.id!==p.id)
      this.notes=this.notes.filter(n=>n.owner!==p.id)
      if(!this.people.length) this.people=[DEMO]
      if(this.person.id===p.id) this.activate(this.people[0])
      this.refreshPair()
      this.persist()
    })
  }
  check():void {
    if(!this.checks.includes(E.today())) {
      this.checks=[E.today(),...this.checks]
      this.persist()
    }
    this.push('每日签到')
  }
  pad(n:number):string { return (n<10?'0':'')+n }
  pickDate(birth:boolean):void {
    this.getUIContext().showDatePickerDialog({
      start:new Date(1901,0,1),end:birth?new Date():new Date(2099,11,31),
      selected:new Date((birth?this.birthday:this.day)+'T12:00:00'),
      onDateAccept:(d:Date)=>{
        const s=d.getFullYear()+'-'+this.pad(d.getMonth()+1)+'-'+this.pad(d.getDate())
        if(birth) this.birthday=s
        else this.changeDay(s)
      }
    })
  }
  pickTime():void {
    this.getUIContext().showTimePickerDialog({
      useMilitaryTime:true,selected:new Date('2000-01-01T'+this.clock+':00'),
      onAccept:(v:TimePickerResult)=>{this.clock=this.pad(v.hour??0)+':'+this.pad(v.minute??0)}
    })
  }
  sign(i:number):string {return E.signs[E.signOf(this.sky.points[i])]+'座'}
  @Builder
  pill(label:()=>string,active:()=>boolean,run:()=>void){
    Text(label()).fontSize(13).fontColor(active()?'#FFFFFF':SOFT).fontWeight(FontWeight.Medium)
      .padding({left:13,right:13,top:9,bottom:9}).borderRadius(19)
      .backgroundColor(active()?TEAL:'#DAFFFFFF').onClick(run)
  }
  @Builder
  action(label:()=>string,run:()=>void){
    Button(label()).fontColor(Color.White).fontSize(16).fontWeight(FontWeight.Bold).width('100%').height(48)
      .linearGradient({angle:108,colors:[['#008FA6',0],['#2276D0',1]]}).borderRadius(24).onClick(run)
  }
  @Builder
  titleBar(title:string,more:()=>string,target:string){
    Row(){
      Text(title).headline(19)
      Blank()
      if(more()){Text(more()+'  ›').accent().padding({top:6,bottom:6}).onClick(()=>this.push(target))}
    }.width('100%')
  }
  @Builder
  line(label:string,value:()=>string,run:()=>void){
    Row({space:8}){
      Text(label).headline(15)
      Blank()
      Text(value()).copyText(13).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis}).constraintSize({maxWidth:'63%'})
      Text('›').fontSize(23).fontColor('#80A2B3')
    }.width('100%').height(49).onClick(run)
  }
  @Builder
  section(label:()=>string,body:()=>string){
    Column({space:8}){
      Text(label()).headline(16)
      Text(body()).copyText(15).lineHeight(25).copyOption(CopyOptions.LocalDevice)
    }.alignItems(HorizontalAlign.Start).panel()
  }
  @Builder
  avatar(size:number){
    Stack() {
      Circle().fill('#E4F5FF').width(size).height(size)
      Image(SIGNS[this.sky.sign]).width(size*0.58).height(size*0.58).objectFit(ImageFit.Contain)
    }.width(size).height(size).border({color:Color.White,width:1.5,radius:size/2})
  }
  @Builder
  personRow(){
    Row({space:9}){
      this.avatar(36)
      Column({space:2}){
        Text(this.person.name+' ⌄').headline(15).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
        Text(this.sign(0)+'  ·  上升'+this.sign(10)).copyText(11)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text('切换档案  ›').accent()
    }.width('100%').onClick(()=>this.push('档案'))
  }
  @Builder
  finder(){
    Row({space:11}){
      Text('源道').headline(26).letterSpacing(1)
      Row({space:7}){
        Image($r('app.media.home_search_new')).width(16).height(16).opacity(0.68)
        Text('搜索星盘、合盘、测试').copyText(12).maxLines(1).layoutWeight(1)
      }.height(36).borderRadius(20).backgroundColor('#9AFFFFFF').border({color:'#CBFFFFFF',width:1})
      .padding({left:12,right:6}).layoutWeight(1).onClick(()=>this.push('搜索'))
      if(!this.checks.includes(E.today())){
        Image($r('app.media.mine_sign_in_icon')).width(62).height(33).objectFit(ImageFit.Contain).onClick(()=>this.check())
      } else {
        Text('已签到').accent().onClick(()=>this.check())
      }
    }.width('100%').height(44)
  }
  @Builder
  report(){
    Stack({alignContent:Alignment.TopStart}){
      Image($r('app.media.home_today_lucky_bg')).width('100%').height(172).objectFit(ImageFit.Fill).opacity(0.98)
      Row().width(194).height(194)
        .radialGradient({center:['50%','50%'], radius:107,colors:[['#CCFFFFFF',0],['#468AFFFD',0.46],['#00FFFFFF',1]]})
        .translate({x:this.gleamX-107,y:this.gleamY-107}).opacity(this.pressed?1:0).hitTestBehavior(HitTestMode.None)
      Column({space:13}){
        Row({space:8}){
          Stack(){this.avatar(32)}.onClick(()=>this.push('档案'))
          Text(this.person.name+' ⌄').headline(14).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
            .constraintSize({maxWidth:'44%'}).onClick(()=>this.push('档案'))
          Text(this.sign(0)).accent(LILAC).fontSize(12)
        }.width('100%')
        Row({space:15}){
          Stack(){
            Progress({value:this.luck.score,total:100,type:ProgressType.Ring})
              .width(87).height(87).color('#09BACC').backgroundColor('#D3EBFB').style({strokeWidth:6})
            Column(){
              Text(''+this.luck.score).headline(34).fontColor('#006F89')
              Text(this.day===E.today()?'今日运势':this.day.slice(5)).accent().fontSize(11)
            }
          }.width(88).height(88)
          Column({space:6}){
            Text(this.luck.title).headline(16).maxLines(2)
            Text(this.luck.tip).copyText(12).lineHeight(18).maxLines(3).textOverflow({overflow:TextOverflow.Ellipsis})
            Text(this.route==='运势'?'查看星历  ›':'查看运势  ›').accent().fontSize(12)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        }.width('100%').onClick(()=>this.push(this.route==='运势'?'星历':'运势'))
        Row({space:12}){
          ForEach(LABELS,(v:string,i:number)=>{
            Column({space:6}){
              Row(){
                Text(v).fontColor(SOFT).fontSize(11)
                Blank()
                Text(String(this.luck.scores[i])).fontSize(12).fontColor(INK).fontWeight(FontWeight.Bold)
              }.width('100%')
              Progress({value:this.luck.scores[i]}).color(COLORS[i]).backgroundColor('#E7EFF6').height(4)
            }.layoutWeight(i===1?1.25:1)
          })
        }.width('100%').onClick(()=>this.push(this.route==='运势'?'星历':'运势'))
      }.padding(16).width('100%')
    }.width('100%').borderRadius(25).clip(true)
    .linearGradient({angle:127,colors:[['#E8FFFFFF',0],['#C0F9FFFE',0.6],['#D5EDF1FF',1]]})
    .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THIN, { colorMode: ThemeColorMode.LIGHT })
    .border({color:Color.White,width:1.2}).shadow({color:'#193488AA',offsetY:7,radius:20})
    .scale({x:this.pressed?0.982:1,y:this.pressed?0.982:1})
    .onTouch((e:TouchEvent)=>{
      if(this.motion && e.touches.length>0 && (e.type===TouchType.Down||e.type===TouchType.Move)){
        this.gleamX=e.touches[0].x
        this.gleamY=e.touches[0].y
        if(!this.pressed) this.animate(()=>{this.pressed=true})
      } else if(this.pressed) { this.animate(()=>{this.pressed=false}) }
    })
  }
  @Builder
  compact(){
    Stack({alignContent:Alignment.TopStart}){
      Image($r('app.media.home_today_lucky_bg')).width('100%').height(155).objectFit(ImageFit.Fill).opacity(0.68)
      Row().width(194).height(194).radialGradient({center:['50%','50%'],radius:100,colors:[['#F9FFFFFF',0],['#6697F9FA',0.44],['#00FFFFFF',1]]})
        .translate({x:this.gleamX-98,y:this.gleamY-98}).opacity(this.pressed?1:0).hitTestBehavior(HitTestMode.None)
      Column({space:10}){
        Row({space:7}){
          this.avatar(26)
          Text(this.person.name+' ⌄').headline(15).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
            .constraintSize({maxWidth:'35%'})
          Text(this.sign(0)).accent().fontSize(12)
          Blank()
          Text('＋ 添加档案').accent().fontSize(12).padding({left:9,right:9,top:5,bottom:5}).borderRadius(14)
            .backgroundColor('#BAFFFFFF').onClick(()=>this.editor())
        }.width('100%').onClick(()=>this.push('档案'))
        Row({space:15}){
          Stack(){
            Progress({value:this.luck.score,total:100,type:ProgressType.Ring}).width(86).height(86)
              .style({strokeWidth:6}).color('#21CCD7').backgroundColor('#D1F1F4')
            Column(){
              Text(''+this.luck.score).headline(32).fontColor('#0DA8BB')
              Text(this.day===E.today()?'今日运势':this.day.slice(5)).copyText(11).lineHeight(14)
            }
          }.width(87).height(87)
          Column({space:8}){
            ForEach(['感情','事业','财富'],(label:string,i:number)=>{
              Row({space:8}){
                Text(label).headline(12).fontWeight(FontWeight.Medium)
                Progress({value:this.luck.scores[i]}).height(7).layoutWeight(1).color(['#FF8CA3','#64B4FC','#FFBA56'][i])
                  .backgroundColor('#E6F2F6')
                Text(String(this.luck.scores[i])).headline(12)
              }.width('100%')
            })
          }.layoutWeight(1)
          Text('›').fontSize(19).fontColor(SOFT)
        }.width('100%').onClick(()=>this.push('运势'))
        Row(){
          Text(this.luck.title).headline(13).fontColor('#175B72').layoutWeight(1).maxLines(1)
          Text(this.luck.phase+'  ·  星历  ›').accent().fontSize(12)
        }.width('100%').onClick(()=>this.push('星历'))
      }.width('100%').padding({left:15,right:15,top:11,bottom:12})
    }.width('100%').height(184).borderRadius(21).clip(true)
    .linearGradient({angle:168,colors:[['#D8FAFFFF',0],['#EDFFFFFF',1]]})
    .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THIN, { colorMode: ThemeColorMode.LIGHT })
    .border({color:Color.White,width:1.2}).shadow({color:'#143488AA',offsetY:7,radius:20})
    .scale({x:this.pressed?0.982:1,y:this.pressed?0.982:1})
    .onTouch((e:TouchEvent)=>{
      if(this.motion && e.touches.length>0 && (e.type===TouchType.Down||e.type===TouchType.Move)){
        this.gleamX=e.touches[0].x;this.gleamY=e.touches[0].y
        if(!this.pressed) this.animate(()=>{this.pressed=true})
      } else if(this.pressed) this.animate(()=>{this.pressed=false})
    })
  }
  @Builder
  tile(ix:number){
    Column({space:5}){
      if(ix===16){
        Column({space:4}){
          ForEach([0,1],(v:number)=>{
            Row({space:4}){
              Rect().width(10).height(10).radius(3).fill('#7DAFCD')
              Rect().width(10).height(10).radius(3).fill(v===0?'#7DAFCD':'#70D9E0')
            }
          })
        }.width(38).height(38).justifyContent(FlexAlign.Center)
      }else{
        Image(ICONS[ix]).width(38).height(38).objectFit(ImageFit.Contain)
      }
      Text(CAPTIONS[ix]).fontColor(INK).fontSize(12).minFontSize(10).maxFontSize(12).maxLines(1).fontWeight(FontWeight.Medium)
    }.layoutWeight(1).height(63).justifyContent(FlexAlign.Center).onClick(()=>this.push(TOOLS[ix]))
  }
  @Builder
  shortcuts(){
    Column({space:10}){
      Row(){ForEach(this.favorites.slice(0,5),(ix:number)=>{this.tile(ix)})}.width('100%')
      Row(){ForEach(this.favorites.slice(5).concat([16]),(ix:number)=>{this.tile(ix)})}.width('100%')
    }.panel().padding({left:5,right:5,top:11,bottom:11})
  }
  promote(i:number):void {
    const list=this.favorites.filter(n=>n!==i)
    this.animate(()=>{this.favorites=[i,...list].slice(0,9)})
    this.persist()
  }
  @Builder
  allTools(){
    this.titleBar('我的常用',()=>'','')
    this.shortcuts()
    Text('点图标打开工具。点「置顶」可调整首页顺序，首页保留最近置顶的九项。').copyText(13)
    this.pill(()=>'恢复默认排序',()=>false,()=>{this.favorites=DEFAULTS.slice();this.persist()})
    Column({space:6}){
      ForEach(TOOLS.slice(0,16),(s:string,i:number)=>{
        Row({space:10}){
          Image(ICONS[i]).width(33).height(33).objectFit(ImageFit.Contain)
          Text(s).headline(15).layoutWeight(1)
          if(this.favorites.includes(i)){Text('第 '+(this.favorites.indexOf(i)+1)+' 位').copyText(12)}
          this.pill(()=>'置顶',()=>this.favorites[0]===i,()=>this.promote(i))
        }.height(49).width('100%').onClick(()=>this.push(s))
      })
    }.panel()
  }
  @Builder
  promo(ix:number){
    Row({space:8}){
      Column({space:5}){
        Text(['你和 TA，默契在哪里？','今天，听听内心的声音','你是 I 人还是 E 人？'][ix]).headline(17).fontColor(ix===0?'#5B3795':'#055D7E')
        Text(['双人合盘  ·  看看你们的相处方式','抽一张塔罗牌，给自己一点灵感','12 道小题，发现你的性格偏好'][ix]).copyText(12).maxLines(1)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Image(ix===0?$r('app.media.hp_design_overview_mascot_current'):ix===1?ICONS[3]:FIGURES[2])
        .objectFit(ImageFit.Contain).width(74).height(72)
    }.padding({left:18,right:12,bottom:4}).height(87).width('100%').borderRadius(19)
      .linearGradient({angle:118,colors:[[ix===0?'#F1E3FF':'#D1F5FF',0],[ix===0?'#FFD9EA':'#D9E0FF',1]]})
      .onClick(()=>this.push(['合盘','塔罗','人格测试'][ix]))
  }
  @Builder
  smallFeature(title:string,subtitle:()=>string,icon:Resource,route:string,tint:string){
    Stack({alignContent:Alignment.BottomEnd}){
      Image(icon).width(61).height(61).objectFit(ImageFit.Contain).rotate({angle:9}).margin({right:5,bottom:4})
      Column({space:4}){
        Text(title).headline(16)
        Text(subtitle()).copyText(11)
      }.alignItems(HorizontalAlign.Start).width('100%').height('100%').padding(13)
    }.height(111).layoutWeight(1).borderRadius(21).border({color:Color.White,width:1})
    .linearGradient({angle:130,colors:[['#F9FFFFFF',0],[tint,1]]}).onClick(()=>this.push(route))
  }
  @Builder
  home(){
    this.finder()
    this.compact()
    this.shortcuts()
    Swiper(){
      ForEach([0,1,2],(i:number)=>{this.promo(i)})
    }.width('100%').height(87).autoPlay(this.motion&&this.tab===0&&!this.route).interval(5800)
      .indicator(new DotIndicator().bottom(5).itemWidth(5).itemHeight(4).selectedItemWidth(12).selectedItemHeight(4).color('#55FFFFFF').selectedColor('#FFFFFF'))
    this.discover()
    Text('本地解读仅供娱乐和自我观察').copyText(11)
  }
  @Builder
  dateRow(){
    Row(){
      this.pill(()=>'‹  前一天',()=>false,()=>this.changeDay(E.shift(this.day,-1)))
      Blank()
      Text(this.day+' ⌄').headline(16).onClick(()=>this.pickDate(false))
      Blank()
      this.pill(()=>'后一天  ›',()=>false,()=>this.changeDay(E.shift(this.day,1)))
    }.width('100%')
    if(this.day!==E.today()){this.pill(()=>'回到今天',()=>false,()=>this.changeDay(E.today()))}
  }
  @Builder
  fortunate(){
    this.dateRow()
    this.report()
    Column({space:12}){
      this.titleBar('七日趋势',()=>'星历','星历')
      Row(){
        ForEach(this.trend,(d:E.Fortune)=>{
          Column({space:6}){
            Text(String(d.score)).accent(d.day===this.day?TEAL:SOFT)
            Row().height((d.score-45)*1.2).width(13).borderRadius(8)
              .backgroundColor(d.day===this.day?'#08B7C7':'#A8DEEC')
            Text(d.day.slice(8)+'日').copyText(11)
          }.layoutWeight(1).onClick(()=>this.changeDay(d.day))
        },(d:E.Fortune)=>d.day+'_'+this.day+'_'+d.score)
      }.alignItems(VerticalAlign.Bottom).width('100%')
    }.panel()
    Column({space:12}){
      this.titleBar('幸运物',()=>'数字 '+this.luck.number+' · '+LUCK[this.luck.lucky],'星历')
      Row(){
        this.token(()=>GEM_ART[this.luck.lucky],()=>GEMS[this.luck.lucky])
        this.token(()=>FLOWER_ART[this.luck.lucky],()=>FLOWERS[this.luck.lucky])
        this.token(()=>FOOD_ART[this.luck.lucky],()=>FOOD[this.luck.lucky])
      }.width('100%')
    }.panel()
    Text('指数由本地星体夹角生成，仅供娱乐。').copyText(12)
  }
  @Builder
  token(icon:()=>Resource,label:()=>string){
    Column({space:5}){
      Image(icon()).width(55).height(55).objectFit(ImageFit.Contain)
      Text(label()).copyText()
    }.layoutWeight(1)
  }
  @Builder
  almanac(){
    this.dateRow()
    Column({space:14}){
      Text(this.dateInfo.date+'  '+this.dateInfo.gan+'日').headline(16)
      if(this.dateInfo.term){Text(this.dateInfo.term).accent()}
      Stack(){
        ForEach([this.luck.elongation],(angle:number)=>{
          Moon({phase:angle})
        })
      }.width(114).height(114).borderRadius(57).backgroundColor('#EAF0FE')
      Text(this.luck.phase+'  ·  月亮在'+this.luck.moon).headline(18)
      Text('月面照亮约 '+this.luck.light+'%  ·  北京时间 12:00').copyText(12)
    }.panel()
    this.section(()=>'宜 '+this.dateInfo.suit+'    忌 '+this.dateInfo.avoid,()=>
      this.dateInfo.motto+'\n\n'+this.dateInfo.author+'  '+this.dateInfo.opus)
    this.action(()=>'查看当日运势',()=>this.push('运势'))
  }
  @Builder
  natal(){
    Column({space:13}){
      this.personRow()
      Row({space:7}){
        this.pill(()=>'本命盘',()=>!this.transit,()=>this.switchChart(false))
        this.pill(()=>'当日星盘',()=>this.transit,()=>this.switchChart(true))
        if(this.transit){Text(this.day.slice(5)+' ⌄').accent().onClick(()=>this.pickDate(false))}
      }
      ForEach([this.planet],(ix:number)=>{
        Wheel({map:this.transitSky,selected:ix})
      },(ix:number)=>String(ix)+'-'+this.transitSky.points[0]+'-'+this.transitSky.points[10])
      Text(this.transitSky.names[this.planet]+'   '+E.format(this.transitSky.points[this.planet])+'   第 '+this.transitSky.houses[this.planet]+' 宫').headline(16)
      Text(this.person.city+'  ·  '+(this.transit?this.day+' 12:00':this.person.day+' '+this.person.time)+'  ·  整宫制').copyText(12)
    }.panel()
    Column({space:9}){
      this.titleBar('星体位置',()=>'读懂星盘','知识库')
      ForEach(this.transitSky.names,(name:string,i:number)=>{
        Row(){
          Text(name).headline(14).width(66)
          Text(E.format(this.transitSky.points[i])).copyText().layoutWeight(1)
          Text('第 '+this.transitSky.houses[i]+' 宫').accent()
        }.width('100%').height(36).padding({left:10,right:10}).borderRadius(10)
        .backgroundColor(this.planet===i?'#D8F4FC':Color.Transparent)
        .onClick(()=>{this.planet=i;this.detailScroll.scrollEdge(Edge.Top)})
      })
    }.panel()
    Column({space:10}){
      this.titleBar('主要相位',()=>'容许度 5°','知识库')
      ForEach(this.transitSky.aspects,(a:E.Aspect)=>{
        Row(){
          Text(this.transitSky.names[a.i]+'   '+a.word+'   '+this.transitSky.names[a.j]).copyText()
          Blank()
          Text(a.orb.toFixed(2)+'°').accent()
        }.width('100%')
      })
    }.panel()
    Text('热带黄道 · 地心视黄经 · 北京时间 UTC+8\n上升与天顶按城市中心坐标近似计算。').copyText(12)
  }
  @Builder
  birth(){
    Column({space:16}){
      this.personRow()
      Text('农历 '+this.bz.lunar+'   属'+this.bz.zodiac).copyText()
      Row({space:6}){
        ForEach(['年柱','月柱','日柱','时柱'],(label:string,i:number)=>{
          Column({space:7}){
            Text(label).accent()
            Text(this.bz.four[i][0]).headline(27)
            Text(this.bz.four[i][1]).headline(27)
            Text(this.bz.elements[i]).accent(LILAC)
            Text(this.bz.sound[i]).copyText(12)
          }.layoutWeight(1).padding({top:14,bottom:14}).borderRadius(16).backgroundColor(i===2?'#D6F6FA':'#EEF5FA')
        })
      }.width('100%')
    }.panel()
    Column({space:15}){
      this.titleBar('五行分布',()=>'排盘说明','知识库')
      ForEach(['木','火','土','金','水'],(v:string,i:number)=>{
        Row({space:16}){
          Text(v).headline(15)
          Progress({value:this.bz.counts[i],total:8}).layoutWeight(1).color(['#44AE88','#E16969','#BB8753','#E1B135','#418DD2'][i])
          Text(String(this.bz.counts[i])).accent()
        }.width('100%')
      })
      Text('按八个干支的主五行计数，不含藏干。出生时刻采用北京时间，未作真太阳时修正。').copyText(12)
    }.panel()
    Column({space:11}){
      Row(){
        Text('四柱详解').headline(18)
        Blank()
        this.pill(()=>'女命',()=>this.sex===0,()=>this.setSex(0))
        this.pill(()=>'男命',()=>this.sex===1,()=>this.setSex(1))
      }.width('100%')
      Row(){
        Text('柱位').copyText(12).width(42)
        ForEach(this.bz.four,(val:string)=>{Text(val).headline(15).layoutWeight(1).textAlign(TextAlign.Center)})
      }.width('100%')
      ForEach(['十神','藏干','副星','地势','空亡'],(val:string,i:number)=>{
        Row(){
          Text(val).copyText(12).width(42)
          ForEach([0,1,2,3],(j:number)=>{
            Text(this.flow.grid[i][j]).fontSize(13).lineHeight(19).fontColor(j===2?TEAL:INK)
              .textAlign(TextAlign.Center).layoutWeight(1)
          })
        }.width('100%')
      })
    }.panel()
    Column({space:12}){
      Row(){
        Text('大运流年').headline(18)
        Blank()
        Text(this.flow.start).copyText(12)
      }.width('100%')
      Scroll(){
        Row({space:6}){
          ForEach(this.flow.decades,(d:X.Decade,i:number)=>{
            Column({space:5}){
              Text(d.label).headline(16).fontColor(this.decade===i?'#FFFFFF':INK)
              Text(String(d.year)).fontSize(12).fontColor(this.decade===i?'#FFFFFF':SOFT)
            }.width(58).padding({top:11,bottom:11}).backgroundColor(this.decade===i?TEAL:'#E9F5FA')
              .borderRadius(14).onClick(()=>{this.decade=i})
          },(d:X.Decade)=>JSON.stringify(d))
        }
      }.scrollable(ScrollDirection.Horizontal).width('100%').scrollBar(BarState.Off)
      ForEach([0,5],(offset:number)=>{
        Row(){
          ForEach([0,1,2,3,4],(j:number)=>{
            Text(this.flow.decades[this.decade].years[offset+j].replace('  ','\n')).fontSize(13).lineHeight(22)
              .textAlign(TextAlign.Center).layoutWeight(1).fontColor(INK)
          })
        }.width('100%')
      })
      Text('点选各步大运，查看对应十年的干支。男女命仅用于本页排盘。').copyText(12)
    }.panel()
    this.action(()=>'调整出生资料',()=>this.editor(this.person))
  }
  setSex(n:number):void {
    this.sex=n;this.decade=0;this.flow=X.periods(this.person,n)
  }
  @Builder
  archives(){
    ForEach(this.people,(p:E.Person)=>{
      Column({space:10}){
        Row(){
          Text(p.name).headline(18).maxLines(1).layoutWeight(1)
          if(p.id===this.person.id) { Text('当前档案').accent() }
          else { this.pill(()=>'切换',()=>true,()=>{this.activate(p);this.persist();this.pop()}) }
        }.width('100%')
        Text(p.day+'  '+p.time+'  ·  '+p.city+'  ·  '+(p.type||'未测试')).copyText(13)
        Row({space:8}){
          this.pill(()=>'编辑',()=>false,()=>this.editor(p))
          if(p.id!==this.person.id) {
            this.pill(()=>'与我合盘',()=>false,()=>{this.other=p;this.push('合盘')})
          }
          Blank()
          Text('删除').fontColor('#C54B6C').fontSize(14).onClick(()=>this.deletePerson(p))
        }.width('100%')
      }.alignItems(HorizontalAlign.Start).panel()
    },(p:E.Person)=>JSON.stringify(p)+'_'+this.person.id)
    this.action(()=>'＋  新建档案',()=>this.editor())
    Text('档案和相关记录只保存在当前设备。').copyText(12)
  }
  @Builder
  form(){
    Column({space:8}){
      TextInput({text:this.nickname,placeholder:'给档案起个名字'}).maxLength(14).height(48).backgroundColor('#EEF6FA')
        .onChange(v=>{this.nickname=v})
      this.line('出生日期',()=>this.birthday,()=>this.pickDate(true))
      this.line('北京时间',()=>this.clock,()=>this.pickTime())
      this.line('出生城市',()=>this.city,()=>this.push('选择城市'))
      this.line('人格类型',()=>this.personality||'未设置',()=>this.push('选择人格'))
    }.panel()
    Text('时间采用 24 小时制。出生城市仅用于计算上升和天顶，不获取设备定位。').copyText(13)
    this.action(()=>'保存档案',()=>this.savePerson())
  }
  @Builder
  chooser(){
    if(this.route==='选择城市'){
      TextInput({text:this.cityInput,placeholder:'输入城市名，如杭州'}).height(48).backgroundColor(Color.White)
        .onChange(v=>{this.cityInput=v})
      Column(){
        if(E.cities(this.cityInput).length===0){Text('未找到城市，请尝试附近的地级市').copyText()}
        ForEach(E.cities(this.cityInput),(city:string)=>{
          this.line(city,()=>city===this.city?'已选':'',()=>{this.city=city;this.pop()})
        })
      }.panel()
    } else {
      Column(){
        ForEach(TYPES,(v:string)=>{
          this.line(v,()=>this.personality===v?'已选':'',()=>{this.personality=v==='未设置'?'':v;this.pop()})
        })
      }.panel()
    }
  }
  @Builder
  together(){
    Column({space:11}){
      Row({space:10}){
        Text(this.person.name).headline(17).maxLines(1).layoutWeight(1).textAlign(TextAlign.Center)
        Image(ICONS[2]).width(42).height(42).objectFit(ImageFit.Contain)
        Text(this.other?.name||'待添加').headline(17).maxLines(1).layoutWeight(1).textAlign(TextAlign.Center)
      }.width('100%')
      Scroll(){
        Row({space:6}){
          ForEach(this.people,(p:E.Person)=>{
            if(p.id!==this.person.id){
              this.pill(()=>p.name,()=>p.id===this.other?.id,()=>{this.other=p;this.refreshPair()})
            }
          },(p:E.Person)=>JSON.stringify(p)+'_'+this.person.id)
          this.pill(()=>'＋ 添加档案',()=>false,()=>this.editor())
        }
      }.width('100%').scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
      if(this.pair){
        Row({space:6}){
          ForEach(GROUPS,(group:string,i:number)=>{
            this.pill(()=>group,()=>this.relation===i,()=>{this.relation=i;this.refreshPair()})
          })
        }
        Text(this.pair.title).headline(25).fontColor(LILAC).margin({top:8})
        Text('太阳星座配对  ·  '+GROUPS[this.relation]).copyText(12)
      } else {Text('再添加一份出生档案，就能对比两人的星盘。').copyText()}
    }.panel()
    if(this.pair){
      Row(){
        ForEach(['总览','组合盘','生辰','人格'],(title:string,i:number)=>{
          this.pill(()=>title,()=>this.viewPair===i,()=>this.animate(()=>{this.viewPair=i}))
        })
      }.width('100%').justifyContent(FlexAlign.SpaceEvenly)
      if(this.viewPair===0){
        this.section(()=>'星体对照',()=>this.pair!.details.join('\n'))
        if(this.pair.texts.length>0){
          ForEach(this.pair.texts,(t:E.PairText)=>{
            this.section(()=>t.title,()=>t.detail+'\n\n'+t.question)
          },(t:E.PairText)=>JSON.stringify(t))
        }else{
          this.section(()=>'更多视角',()=>'点组合盘看两人的星体中点，点生辰对照四柱。填写两人的性格类型后，可以模拟不同情景下的对话。')
        }
      } else if(this.reportPair){
        if(this.viewPair===1){
          Column({space:12}){
            Text(this.reportPair.theme).headline(19).fontColor(LILAC)
            ForEach(this.reportPair.rows,(r:X.Star)=>{
              Row(){
                Text(r.star).headline(13).width('19%')
                Text(r.value).copyText(12).layoutWeight(1)
                Text(r.house+' 宫').copyText(12).width('15%')
                Text(r.tag).accent().fontSize(12)
              }.width('100%')
            },(r:X.Star)=>JSON.stringify(r))
            Text('以两人同名星体的短弧中点排盘，采用整宫制。主题按宫位标签权重归纳。').copyText(12)
          }.panel()
          ForEach(this.reportPair.lessons,(r:X.Lesson)=>{
            this.section(()=>r.title,()=>r.body)
          },(r:X.Lesson)=>JSON.stringify(r))
        }else if(this.viewPair===2){
          this.section(()=>'日主与相处方式',()=>this.reportPair!.masters.join('\n\n'))
          this.section(()=>'天干地支对照',()=>this.reportPair!.matches.join('\n')||'没有匹配到干支组合。')
        }else if(this.reportPair.dialogues.length){
          Row(){
            Image(FIGURES[TYPES.indexOf(this.person.type)]).height(103).layoutWeight(1).objectFit(ImageFit.Contain)
            Text(this.person.type+' × '+this.other?.type).headline(16)
            Image(FIGURES[TYPES.indexOf(this.other?.type??'')]).height(103).layoutWeight(1).objectFit(ImageFit.Contain)
          }.panel()
          ForEach(this.reportPair.dialogues,(d:X.Dialogue)=>{
            Column({space:10}){
              Text(d.title).headline(17)
              Text(d.first).copyText()
              Text('换一种说法').accent()
              Text(d.next).copyText().fontColor(INK)
              Text(d.hint).accent(LILAC)
            }.panel().alignItems(HorizontalAlign.Start)
          },(d:X.Dialogue,i:number)=>String(i)+JSON.stringify(d))
        }else{
          this.section(()=>'先填写两人的人格类型',()=>'在档案中设置四个字母的人格类型，或分别完成小测，就能查看两人的情景对话。')
        }
      }
    }
    this.action(()=>'管理档案',()=>this.push('档案'))
  }
  answer(v:number):void {
    this.animate(()=>{this.answers=[...this.answers,v]})
    if(this.answers.length===QUIZ.length){
      const code=result(this.answers)
      const p:E.Person={id:this.person.id,name:this.person.name,day:this.person.day,time:this.person.time,city:this.person.city,type:code}
      this.people=this.people.map(t=>t.id===p.id?p:t)
      this.person=p
      this.add('测试','人格偏好 · '+code,this.traits(code))
    }
  }
  traits(code:string):string {
    return code.split('').map(x=>x+'    '+TRAITS['EISNTFJP'.indexOf(x)]).join('\n')
  }
  @Builder
  quiz(){
    if(this.answers.length<QUIZ.length){
      Column({space:20}){
        Image(ICONS[5]).width(90).height(90).objectFit(ImageFit.Contain)
        Text('第 '+(this.answers.length+1)+' 题  /  '+QUIZ.length).accent()
        Progress({value:this.answers.length+1,total:QUIZ.length}).color(TEAL).width('95%')
        Text(QUIZ[this.answers.length][0]).headline(20).lineHeight(30).width('100%')
        ForEach([0,1],(v:number)=>{
          Button(QUIZ[this.answers.length][v+1]).width('100%').height(54).fontColor(INK).fontSize(15)
            .backgroundColor(v===0?'#DCF6FC':'#EDE6FF').onClick(()=>this.answer(v))
        })
        if(this.answers.length){this.pill(()=>'上一题',()=>false,()=>{this.answers=this.answers.slice(0,-1)})}
      }.panel()
    } else {
      Column({space:12}){
        Image(FIGURES[TYPES.indexOf(result(this.answers))]).width(123).height(147).objectFit(ImageFit.Contain)
        Text('本次人格偏好').accent()
        Text(result(this.answers)).headline(42).fontColor(LILAC)
        Text(this.traits(result(this.answers))).copyText(16).lineHeight(34)
        Text('已写入「'+this.person.name+'」').accent()
      }.panel()
      this.action(()=>'查看双人合盘',()=>this.push('合盘'))
      this.pill(()=>'重新测试',()=>false,()=>{this.answers=[]})
    }
    Text('原创趣味小测，用于观察日常偏好，不作专业心理评估。').copyText(12)
  }
  drawCards():void {
    this.viewing=0
    this.animate(()=>{this.cards=E.draw(this.mode===0?1:3)})
    this.add('塔罗',this.topic.trim()||this.cards.map(c=>c.title).join(' / '),
      this.cards.map((c,i)=>(this.mode===1?['过去','现在','未来'][i]+'  ':'')+c.title+'\n'+c.text).join('\n\n'),this.cards[0].id)
  }
  roll():void {
    this.animate(()=>{this.spins+=1;this.dice=E.dice()})
    this.add('星骰',this.topic.trim()||this.dice.map(t=>t.title).join(' · '),
      this.dice.map(t=>t.title+'\n'+t.text).join('\n\n'))
  }
  @Builder
  question(){
    TextInput({text:this.topic,placeholder:'写下想问的事（可选）'}).height(48).maxLength(80).backgroundColor('#F5FFFFFF')
      .onChange(v=>{this.topic=v})
  }
  @Builder
  tarot(){
    if(!this.cards.length) {
      this.question()
      Row({space:8}){
        this.pill(()=>'单张指引',()=>this.mode===0,()=>{this.mode=0})
        this.pill(()=>'时间三张牌',()=>this.mode===1,()=>{this.mode=1})
      }
      Stack(){
        ForEach([-2,-1,0,1,2],(n:number)=>{
          Image($r('app.media.tarot_select_card_back')).width(114).height(190)
            .rotate({angle:n*13,centerX:'50%',centerY:'140%'}).shadow({color:'#365F3999',radius:12})
            .onClick(()=>this.drawCards())
        })
      }.height(270).width('100%')
      this.action(()=>this.mode===0?'抽取一张牌':'抽取三张牌',()=>this.drawCards())
    } else {
      if(this.topic){Text(this.topic).headline(18)}
      Row({space:8}){
        ForEach(this.cards,(c:E.Drawn,i:number)=>{
          Column({space:7}){
            if(this.mode===1){Text(['过去','现在','未来'][i]).accent(this.viewing===i?TEAL:SOFT)}
            Image(TAROT[c.id]).width(this.mode===0?145:'100%').aspectRatio(0.6).borderRadius(7)
              .rotate({angle:c.down?180:0}).opacity(this.viewing===i?1:0.62)
              .shadow({radius:10,color:'#305C448E',offsetY:3})
            Text(c.title).fontSize(this.mode===0?17:11).fontColor(this.viewing===i?LILAC:SOFT)
          }.layoutWeight(1).onClick(()=>{this.viewing=i})
          .transition(TransitionEffect.scale({x:0.3,y:0.75}).combine(TransitionEffect.OPACITY))
        },(c:E.Drawn)=>String(c.id))
      }.width('100%')
      this.section(()=>this.cards[this.viewing]?.tags??'',()=>this.cards[this.viewing]?.text??'')
      this.action(()=>'重新抽牌',()=>{this.cards=[];this.viewing=0})
    }
    Text('随机抽取 · 释义仅供娱乐 · 自动存入消息').copyText(12)
  }
  @Builder
  astroDice(){
    this.question()
    Image(ICONS[4]).width(86).height(86).objectFit(ImageFit.Contain).rotate({angle:this.spins*360}).onClick(()=>this.roll())
    if(this.dice.length){
      Row({space:8}){
        ForEach(this.dice,(t:E.Die,i:number)=>{
          Column({space:7}){
            Text(['星体','星座','宫位'][i]).copyText(12)
            Text(t.title).headline(16).fontColor(COLORS[i])
          }.layoutWeight(1).padding(12).backgroundColor('#EAFFFFFF').borderRadius(18)
        })
      }.width('100%')
    }
    this.action(()=>this.dice.length?'再掷一次':'掷出星骰',()=>this.roll())
    ForEach(this.dice,(t:E.Die)=>{
      this.section(()=>t.title,()=>t.text)
    })
    Text('随机星骰 · 仅供娱乐 · 自动存入消息').copyText(12)
  }
  @Builder
  faces(start:number){
    Row(){
      ForEach([0,1,2,3,4],(i:number)=>{
        Column({space:3}){
          Image(FACES[i+start]).width(42).height(42).objectFit(ImageFit.Contain)
          Text(MOODS[i+start]).fontSize(12).fontColor(INK)
        }.layoutWeight(1).padding({top:4,bottom:7}).borderRadius(16)
        .backgroundColor(this.route==='心情日记'&&this.mood===i+start?'#A1EBFA':Color.Transparent)
        .onClick(()=>{this.mood=i+start;if(this.route!=='心情日记')this.push('心情日记')})
      })
    }.width('100%')
  }
  @Builder
  journal(){
    Column({space:8}){
      this.faces(0)
      this.faces(5)
      TextArea({text:this.writing,placeholder:'今天有什么想记住的事？'}).maxLength(600).height(116)
        .fontSize(15).backgroundColor('#F0F6FC').onChange(v=>{this.writing=v})
      this.action(()=>'记录「'+MOODS[this.mood]+'」',()=>{
        this.add('心情',MOODS[this.mood],this.writing.trim()||'今天的心情是'+MOODS[this.mood]+'。',this.mood)
        this.writing=''
        this.tell('已保存到当前档案')
      })
    }.panel()
    this.titleBar('心情足迹',()=>'全部记录','全部记录')
    this.listNotes(()=>this.personal('心情'))
  }
  @Builder
  listNotes(items:()=>Note[]){
    if(!items().length){
      Column({space:12}){
        Image(ICONS[6]).width(58).height(58)
        Text('还没有记录').headline(16)
        Text('当前档案的内容会出现在这里').copyText(13)
      }.panel().padding(28)
    }
    ForEach(items(),(n:Note)=>{
      Row({space:12}){
        Image(this.noteArt(n)).width(44).height(48).objectFit(ImageFit.Contain).borderRadius(8)
        Column({space:5}){
          Row(){
            Text(n.kind).accent()
            Blank()
            Text(n.day).copyText(11)
          }.width('100%')
          Text(n.title).headline(15).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
          Text(n.body.replace(/\n/g,' ')).copyText(12).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      }.panel().onClick(()=>{this.selected=n;this.push('记录详情')})
    },(n:Note)=>String(n.id))
  }
  noteArt(n:Note):Resource {
    if(n.kind==='心情')return FACES[n.icon]
    if(n.kind==='塔罗')return TAROT[n.icon]
    if(n.kind==='星骰')return ICONS[4]
    if(n.kind==='问答') return $r('app.media.askm_chat_xiaoce_ai_2')
    if(n.kind==='沙盘')return ICONS[11]
    if(n.kind==='树洞')return $r('app.media.tree_hole_logo')
    if(n.kind==='咨询草稿')return ICONS[14]
    if(n.kind==='动态')return NAV_ON[1]
    return ICONS[5]
  }
  @Builder
  readNote(){
    if(this.selected){
      Image(this.noteArt(this.selected)).width(100).height(this.selected.kind==='塔罗'?165:92).objectFit(ImageFit.Contain)
      Text(this.selected.kind+'   ·   '+this.selected.day).accent()
      this.section(()=>this.selected!.title,()=>this.selected!.body)
      this.pill(()=>'删除这条记录',()=>false,()=>this.confirm('删除后将无法恢复。',()=>{
        this.notes=this.notes.filter(n=>n.id!==this.selected?.id)
        this.persist();this.pop()
      }))
    }
  }
  @Builder
  guideItem(i:number){
    Row({space:12}){
      Image(ICONS[TOOLS.indexOf(GUIDE_TO[i])]).width(48).height(48).objectFit(ImageFit.Contain)
      Column({space:5}){
        Text(GUIDES[i]).headline(15)
        Text(DETAILS[i]).copyText(12).maxLines(2).textOverflow({overflow:TextOverflow.Ellipsis})
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      Text('›').fontSize(22).fontColor(SOFT)
    }.panel().onClick(()=>{this.guide=i;this.push('星空小课')})
  }
  @Builder
  reader(){
    Image(ICONS[TOOLS.indexOf(GUIDE_TO[this.guide])]).width(87).height(87).objectFit(ImageFit.Contain)
    this.section(()=>GUIDES[this.guide],()=>DETAILS[this.guide])
    this.pill(()=>this.likes.includes(this.guide)?'已收藏  ·  取消':'＋  收藏文章',()=>false,()=>{
      this.likes=this.likes.includes(this.guide)?this.likes.filter(i=>i!==this.guide):[this.guide,...this.likes]
      this.persist()
    })
    this.action(()=>'去看'+GUIDE_TO[this.guide],()=>this.push(GUIDE_TO[this.guide]))
  }
  @Builder
  search(){
    TextInput({text:this.query,placeholder:'输入工具名或感兴趣的话题'}).height(48).backgroundColor(Color.White)
      .onChange(v=>{this.query=v})
    Column(){
      ForEach(TOOLS.filter(x=>x.includes(this.query.trim())),(name:string)=>{
        this.line(name,()=>'',()=>this.push(name))
      })
      if(!TOOLS.some(x=>x.includes(this.query.trim()))){Text('没有匹配的工具').copyText()}
    }.panel()
    ForEach(GUIDES.filter(x=>x.includes(this.query.trim())),(q:string)=>{
      this.guideItem(GUIDES.indexOf(q))
    })
  }
  @Builder
  checkIn(){
    Column({space:12}){
      Image(FACES[0]).width(82).height(82)
      Text('今日已签到').headline(23)
      Text('累计记录 '+this.checks.length+' 天').accent()
      Row(){
        ForEach([-6,-5,-4,-3,-2,-1,0],(i:number)=>{
          Column({space:7}){
            Text(E.shift(E.today(),i).slice(8)+'日').copyText(12)
            Text(this.checks.includes(E.shift(E.today(),i))?'✓':'·').headline(16).fontColor(TEAL)
          }.layoutWeight(1)
        })
      }.width('100%')
    }.panel()
    this.action(()=>'写下今天的心情',()=>this.push('心情日记'))
  }
  @Builder
  discover(){
    Row(){
      ForEach(['推荐','动态','收藏','星座','测试'],(v:string,i:number)=>{
        Column({space:5}){
          Text(v).fontSize(this.channel===i?18:15).fontWeight(this.channel===i?FontWeight.Bold:FontWeight.Medium)
            .fontColor(this.channel===i?INK:SOFT)
          Rect().width(17).height(4).radius(2).fill(this.channel===i?'#20CED9':Color.Transparent)
        }.height(33).justifyContent(FlexAlign.End).layoutWeight(1).onClick(()=>this.animate(()=>{this.channel=i}))
      })
    }.width('100%')
    if(this.channel===1){
      Column({space:10}){
        TextArea({text:this.post,placeholder:'记一条只保存在本机的动态'}).height(88).maxLength(500)
          .backgroundColor('#EFF7FC').onChange(v=>{this.post=v})
        this.action(()=>'保存到本地动态',()=>{
          if(!this.post.trim()){this.tell('请先填写内容');return}
          this.add('动态',this.person.name,this.post.trim())
          this.post=''
        })
      }.panel()
      this.listNotes(()=>this.personal('动态'))
    } else if(this.channel===2){
      this.collections()
    } else if(this.channel===3){
      this.zodiac()
    } else if(this.channel===4){
      this.play()
    } else {
      Row({space:11}){
        this.smallFeature('八字排盘',()=>'十神 · 大运流年',ICONS[1],'八字','#FFE7CA')
        this.smallFeature('塔罗指引',()=>'抽一张今日牌',ICONS[3],'塔罗','#E0D8FF')
      }.width('100%')
      ForEach(GUIDES,(v:string,i:number)=>{this.guideItem(i)})
    }
  }
  @Builder
  collections(){
    if(!this.likes.length){this.section(()=>'还没有收藏',()=>'在首页推荐中打开文章，点收藏就能在这里找到。')}
    ForEach(this.likes,(i:number)=>{this.guideItem(i)})
  }
  chooseMethod():void {
    this.getUIContext().showActionSheet({ title:'选择解读工具',message:'当前使用'+this.askLabels[this.chatTool],sheets:this.askLabels.map((label:string,i:number):SheetInfo=>{
      const info:SheetInfo={title:label,action:()=>{this.chatTool=i}}
      return info
    }) })
  }
  sendAsk(q:string):void {
    if(!q.trim()){this.tell('写下一个问题吧');return}
    this.getUIContext().getFocusController().clearFocus()
    const reply=X.reply(this.person,q,this.chatTool,this.longReply)
    this.add('问答',q.trim(),this.askLabels[this.chatTool]+'解读  ·  '+this.person.name+'\n'+reply,this.chatTool)
    this.chatInput='';this.chatting=true
  }
  @Builder
  ask(){
    Row({space:18}){
      ForEach(['源道解读','真人 1v1'],(s:string,i:number)=>{
        Text(s).headline(this.chatMode===i?21:16).fontColor(this.chatMode===i?INK:SOFT)
          .onClick(()=>{this.chatMode=i})
      })
      Blank()
      Text('历史记录').accent().onClick(()=>this.push('全部记录'))
    }.width('100%').height(45)
    if(this.chatMode===0){
      if(!this.chatting||!this.personal('问答').length){
        Column({space:7}){
          Image($r('app.media.main_fortune_card_xiaoce')).width(98).height(87).objectFit(ImageFit.Contain)
          Text('你好，'+this.person.name).headline(22)
          Text('关于自己和身边的人，你想问些什么？').copyText(14)
        }.width('100%').padding({top:10,bottom:6})
        Column({space:6}){
          Row(){
            Text('猜你想问').headline(16)
            Blank()
            Text('换一批  ↻').accent().onClick(()=>{this.promptSet=1-this.promptSet})
          }.height(38).width('100%')
          ForEach([0,1,2,3],(i:number)=>{
            Row({space:10}){
              Text(this.prompts[i+this.promptSet*4]).fontSize(15).fontColor(INK).layoutWeight(1)
              Text('↗').fontColor(TEAL).fontSize(17)
            }.width('100%').height(42).onClick(()=>this.sendAsk(this.prompts[i+this.promptSet*4]))
            if(i<3){Divider().color('#10256370')}
          })
        }.panel()
      }else{
        ForEach(this.personal('问答').slice(0,1),(n:Note)=>{
          Row(){
            Blank()
            Text(n.title).fontSize(15).fontColor(INK).padding(14).borderRadius(18)
              .backgroundColor('#AFF0F5').constraintSize({maxWidth:'88%'})
          }.width('100%')
          Row({space:8}){
            Image($r('app.media.askm_chat_xiaoce_ai_2')).width(40).height(40).objectFit(ImageFit.Contain)
            Text(n.body).copyText(15).fontColor(INK).layoutWeight(1).padding(16).backgroundColor('#F6FFFFFF')
              .borderRadius(19).copyOption(CopyOptions.LocalDevice)
          }.width('100%').alignItems(VerticalAlign.Top)
        },(n:Note)=>String(n.id))
        this.pill(()=>'＋ 新问题',()=>false,()=>{this.chatting=false})
      }
      Column({space:11}){
        Scroll(){
          Row({space:6}){
            this.pill(()=>this.askLabels[this.chatTool]+' ⌄',()=>true,()=>this.chooseMethod())
            this.pill(()=>this.person.name+' ⌄',()=>false,()=>this.push('档案'))
            this.pill(()=>'深入解读',()=>this.longReply,()=>{this.longReply=!this.longReply})
            this.pill(()=>'灵魂伴侣  ›',()=>false,()=>this.push('合盘'))
          }
        }.width('100%').scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
        Row({space:8}){
          TextInput({text:this.chatInput,placeholder:'说说你想了解的事…'}).fontSize(15).maxLength(180).height(46)
            .layoutWeight(1).backgroundColor('#F2F8FC').onChange(v=>{this.chatInput=v})
            .enterKeyType(EnterKeyType.Send).onSubmit(()=>this.sendAsk(this.chatInput))
          Button('↑',{type:ButtonType.Circle}).fontSize(22).width(42).height(42).backgroundColor('#12BFCF')
            .onClick(()=>this.sendAsk(this.chatInput)).accessibilityText('发送')
        }.width('100%')
      }.panel().padding(12)
      Text('本机规则解读，仅供娱乐。点左侧标签可切换星盘、八字、塔罗和星骰。').copyText(12)
    }else{this.consult(true)}
  }
  @Builder
  consult(draft:boolean){
    Column({space:11}){
      Image(draft?ICONS[14]:$r('app.media.tree_hole_logo')).width(62).height(62).objectFit(ImageFit.Contain)
      Text(draft?'整理咨询问题':'我的树洞').headline(19)
      Text(draft?'此版本未接入真人服务。可以先整理问题，保存在本机。':'只记录在当前档案，不会发送给其他人。').copyText(13)
      TextArea({text:draft?this.draftText:this.treeText,placeholder:draft?'发生了什么？你希望获得哪些帮助？':'想说什么就写在这里…'})
        .height(145).maxLength(900).backgroundColor('#F2F7FB').onChange(t=>{if(draft)this.draftText=t;else this.treeText=t})
      this.action(()=>draft?'保存咨询草稿':'放进树洞',()=>{
        const t=(draft?this.draftText:this.treeText).trim()
        if(!t){this.tell('请先写下内容');return}
        this.add(draft?'咨询草稿':'树洞',t.slice(0,20),t)
        if(draft)this.draftText='';else this.treeText=''
        this.tell('已保存在本机')
      })
    }.panel()
    this.listNotes(()=>this.personal(draft?'咨询草稿':'树洞'))
  }
  @Builder
  online(){
    this.titleBar('在线',()=>'我的记录','全部记录')
    Row({space:8}){
      ForEach(['倾诉','真人咨询','自助工具'],(s:string,i:number)=>{
        this.pill(()=>s,()=>this.onlineMode===i,()=>{this.onlineMode=i})
      })
    }.width('100%')
    if(this.onlineMode===0){this.consult(false)}
    else if(this.onlineMode===1){this.consult(true)}
    else{this.play()}
  }
  @Builder
  history(){
    Scroll(){
      Row({space:7}){
        ForEach(['全部','塔罗','星骰','心情','测试','动态','问答','沙盘','树洞','咨询草稿'],(v:string,i:number)=>{
          this.pill(()=>v,()=>this.filter===i,()=>{this.filter=i})
        })
      }
    }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
    this.listNotes(()=>this.personal(this.historyKinds[this.filter]))
  }
  @Builder
  inbox(){
    this.titleBar('消息',()=>'全部记录','全部记录')
    Row({space:6}){
      ForEach(['全部','问答','心情','互动'],(s:string,i:number)=>{
        this.pill(()=>s,()=>this.inboxMode===i,()=>{this.inboxMode=i})
      })
    }.width('100%')
    if(this.inboxMode===0){
      Column({space:12}){
        this.personRow()
        Divider().color('#123176A6')
        Row({space:11}){
          Image($r('app.media.askm_chat_xiaoce_ai_2')).width(46).height(46).objectFit(ImageFit.Contain)
          Column({space:4}){
            Text('源道解读').headline(16)
            Text(this.personal('问答')[0]?.title??'基于档案，开始一个新问题').copyText(13).maxLines(1)
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text('›').headline(22).fontColor(SOFT)
        }.width('100%').onClick(()=>{this.chatMode=0;this.tabs.changeIndex(2)})
        Row({space:11}){
          Image(ICONS[12]).width(46).height(46).objectFit(ImageFit.Contain)
          Column({space:4}){
            Text('陪伴小星').headline(16)
            Text('今天过得怎么样？来记下心情吧').copyText(13)
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Text('›').headline(22).fontColor(SOFT)
        }.width('100%').onClick(()=>this.push('陪伴小星'))
      }.panel()
    }
    this.titleBar('最近记录',()=>'仅本机','关于源道')
    this.listNotes(()=>this.personal().filter(n=>this.inboxMode===0||(this.inboxMode===1&&['问答','星骰','塔罗'].includes(n.kind))
      ||(this.inboxMode===2&&['心情','树洞'].includes(n.kind))||(this.inboxMode===3&&['沙盘','动态','测试','咨询草稿'].includes(n.kind))).slice(0,15))
  }
  @Builder
  mine(){
    this.titleBar('我的',()=>'档案管理','档案')
    Column({space:12}){
      this.avatar(66)
      Text(this.person.name).headline(22)
      Text(this.person.city+'  ·  '+this.person.day+'  '+this.person.time).copyText(13)
      Text('太阳'+this.sign(0)+'    月亮'+this.sign(1)+'    上升'+this.sign(10)).accent()
      this.pill(()=>'编辑资料',()=>true,()=>this.editor(this.person))
    }.panel()
    Column(){
      this.line('人格偏好',()=>this.person.type||'去测试',()=>this.push('人格测试'))
      this.line('每日签到',()=>'累计 '+this.checks.length+' 天',()=>this.check())
      this.line('我的记录',()=>this.personal().length+' 条',()=>this.push('全部记录'))
      this.line('文章收藏',()=>this.likes.length+' 篇',()=>this.push('文章收藏'))
    }.panel()
    Column(){
      Row(){
        Text('交互动效').headline(15)
        Blank()
        Toggle({type:ToggleType.Switch,isOn:this.motion}).selectedColor(TEAL)
          .onChange((on:boolean)=>{this.motion=on;this.persist()})
      }.height(46).width('100%')
      this.line('装扮商城',()=>this.themes[this.theme],()=>this.push('装扮商城'))
      this.line('关于源道',()=>'1.1.0',()=>this.push('关于源道'))
    }.panel()
  }
  @Builder
  about(){
    Image($r('app.media.app_icon')).width(78).height(78).borderRadius(22)
    Text('源道  1.1.0').headline(22)
    this.section(()=>'鸿蒙 7 · API 26',()=>this.supported?'系统支持沉浸式材质，实际效果随设备和系统设置调整。':'设备未启用沉浸式材质，当前使用系统兼容样式和半透明渐变。')
    this.section(()=>'本机数据',()=>'无需登录，不连接测测服务器。出生资料、记录和动态仅存本机，删除档案会一并移除关联记录。收藏、签到和动效偏好由本机档案共享。')
    this.section(()=>'内容说明',()=>'素材、牌义和部分关系解读来自提供的测测 10.68.0 安装包。星体计算使用 Astronomy Engine，历法使用 lunar-javascript。运势、合盘与趣味小测仅供娱乐。')
    this.pill(()=>'清空本机数据',()=>false,()=>this.confirm('清除所有档案、记录、签到和收藏，恢复示例档案。',()=>{
      this.people=[DEMO];this.notes=[];this.likes=[];this.checks=[];this.topic='';this.post='';this.writing=''
      this.cards=[];this.dice=[];this.answers=[];this.selected=undefined;this.motion=true;this.theme=0;this.favorites=DEFAULTS.slice()
      this.activate(DEMO);this.persist();this.stack=[];this.pop()
    }))
  }
  @Builder
  zodiac(){
    Column({space:12}){
      ForEach([0,4,8],(offset:number)=>{
        Row(){
          ForEach([0,1,2,3],(ix:number)=>{
            Column({space:4}){
              Image(SIGNS[ix+offset]).width(34).height(34).objectFit(ImageFit.Contain)
              Text(E.signs[ix+offset]+'座').fontSize(13).fontColor(INK)
            }.layoutWeight(1).padding(7).borderRadius(16)
            .backgroundColor(this.selectedSign===ix+offset?'#B5EDF5':Color.Transparent)
            .onClick(()=>this.animate(()=>{this.selectedSign=ix+offset}))
          })
        }.width('100%')
      })
    }.panel()
    Column({space:9}){
      Image(SIGNS[this.selectedSign]).height(84).width(84).objectFit(ImageFit.Contain)
      Text(X.zodiac(this.selectedSign).title).headline(23)
      Text(X.zodiac(this.selectedSign).element+'    守护星 · '+X.zodiac(this.selectedSign).ruler).accent()
      Text(X.zodiac(this.selectedSign).profile).copyText(15)
      Text(X.zodiac(this.selectedSign).tip).copyText(15).fontColor(TEAL)
    }.panel()
    this.section(()=>this.person.name+'的星座',()=>'太阳'+this.sign(0)+'    月亮'+this.sign(1)+'    上升'+this.sign(10))
    this.action(()=>'查看完整星盘',()=>this.push('星盘'))
  }
  put(n:number):void {
    const v=this.tray.slice()
    v[n]=v[n]===this.piece?-1:this.piece
    this.animate(()=>{this.tray=v})
  }
  saveTray():void {
    if(!this.tray.some(t=>t>=0)){this.tell('先选一件物品放进沙盘');return}
    const places=['左上','上方','右上','左边','中心','右边','左下','下方','右下']
    const lines=this.tray.map((v,i)=>v===-1?'':places[i]+' · '+this.pieces[v]).filter(t=>t)
    this.add('沙盘',this.tray[4]<0?'留白的中心':this.pieces[this.tray[4]]+'在中央',lines.join('\n')+'\n\n'+this.journalText)
    this.journalText='';this.tell('已保存到消息')
  }
  @Builder
  sand(){
    Text('选好一件物品，轻点沙盘放置，再点同一位置可以移除。').copyText()
    Column({space:5}){
      ForEach([0,3,6],(start:number)=>{
        Row({space:5}){
          ForEach([0,1,2],(n:number)=>{
            Stack(){
              if(this.tray[start+n]>=0){
                Image(this.toys[this.tray[start+n]]).width('72%').height('72%').objectFit(ImageFit.Contain)
                  .transition(TransitionEffect.scale({x:0.4,y:0.4}).combine(TransitionEffect.OPACITY))
              }else{Text('＋').fontColor('#927960').fontSize(20)}
            }.layoutWeight(1).aspectRatio(1.14).borderRadius(17).backgroundColor('#42FFFFFF').onClick(()=>this.put(start+n))
          })
        }.width('100%')
      })
    }.padding(11).borderRadius(25).width('100%').linearGradient({angle:160,colors:[['#F1CF97',0],['#FBE8C2',0.66],['#91DCE2',1]]})
    Column({space:6}){
      ForEach([0,4],(start:number)=>{
        Row(){
          ForEach([0,1,2,3],(i:number)=>{
            Column({space:4}){
              Image(this.toys[start+i]).width(34).height(34).objectFit(ImageFit.Contain)
              Text(this.pieces[start+i]).copyText(12)
            }.padding(4).layoutWeight(1).borderRadius(14).backgroundColor(this.piece===start+i?'#C5EFF8':Color.Transparent)
            .onClick(()=>{this.piece=start+i})
          })
        }.width('100%')
      })
    }.panel()
    TextArea({text:this.journalText,placeholder:'哪件物品最像现在的你？'}).height(84).backgroundColor(Color.White)
      .maxLength(400).onChange(t=>{this.journalText=t})
    this.action(()=>'保存我的沙盘',()=>this.saveTray())
    this.pill(()=>'重新摆放',()=>false,()=>{this.tray=[-1,-1,-1,-1,-1,-1,-1,-1,-1]})
    this.listNotes(()=>this.personal('沙盘'))
  }
  @Builder
  companion(){
    Column({space:12}){
      Image($r('app.media.ai_elf_small')).width(187).height(157).objectFit(ImageFit.Contain)
      Text('陪伴小星').headline(22)
      Text('和小星一起记录了 '+this.personal('心情').length+' 次心情').accent()
      Text(this.personal('心情').length?'上一次，你说你感到'+this.personal('心情')[0].title+'。今天呢？':'认识你的第一天，想听听今天的心情。').copyText()
      this.faces(0)
      this.faces(5)
    }.panel()
    this.titleBar('最近的心情',()=>'心情日记','心情日记')
    this.listNotes(()=>this.personal('心情').slice(0,4))
  }
  @Builder
  shop(){
    Text('首页配色  ·  本机免费装扮').copyText(15)
    ForEach(this.themes,(s:string,i:number)=>{
      Row({space:12}){
        Circle().width(52).height(52).fill(this.palettes[i])
        Text(s).headline(17).layoutWeight(1)
        this.pill(()=>this.theme===i?'已使用':'使用',()=>this.theme===i,()=>{this.animate(()=>{this.theme=i});this.persist()})
      }.panel()
    })
  }
  @Builder
  play(){
    this.titleBar('认识自己',()=>'全部工具','更多')
    Row({space:11}){
      this.smallFeature('I人 E人',()=>this.person.type||'测测你的偏好',ICONS[5],'人格测试','#FFDCE8')
      this.smallFeature('双人合盘',()=>'看看相处方式',ICONS[2],'合盘','#E3D8FF')
    }.width('100%')
    Row({space:11}){
      this.smallFeature('抽塔罗',()=>'单张或三张牌',ICONS[3],'塔罗','#EEDBFF')
      this.smallFeature('掷星骰',()=>'星体与宫位',ICONS[4],'星骰','#FFE4C7')
    }.width('100%')
    Row({space:11}){
      this.smallFeature('心灵沙盘',()=>'摆出你的故事',ICONS[11],'沙盘','#FFE8B9')
      this.smallFeature('陪伴小星',()=>'和我说说今天',ICONS[12],'陪伴小星','#D7F9F3')
    }.width('100%')
    Column(){
      this.line('四柱八字',()=>'大运流年',()=>this.push('八字'))
      this.line('星历',()=>this.luck.phase,()=>this.push('星历'))
      this.line('星盘',()=>'本命与行运',()=>this.push('星盘'))
    }.panel()
  }
  @Builder
  content(i:number){
    Scroll(){
      Column({space:14}){
        if(i===0){this.home()}
        else if(i===1){this.inbox()}
        else if(i===2){this.ask()}
        else if(i===3){this.online()}
        else {this.mine()}
      }.width('100%').constraintSize({maxWidth:576}).padding({top:this.top+8,left:16,right:16,bottom:122})
    }.width('100%').height('100%').align(Alignment.Top).scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring,{alwaysEnabled:true})
  }
  @Builder
  pageBody(){
    if(this.route==='星盘'){this.natal()}
    else if(this.route==='八字'){this.birth()}
    else if(this.route==='合盘'){this.together()}
    else if(this.route==='塔罗'){this.tarot()}
    else if(this.route==='星骰'){this.astroDice()}
    else if(this.route==='人格测试'){this.quiz()}
    else if(this.route==='心情日记'){this.journal()}
    else if(this.route==='星历'){this.almanac()}
    else if(this.route==='运势'){this.fortunate()}
    else if(this.route==='更多'){this.allTools()}
    else if(this.route==='星座'){this.zodiac()}
    else if(this.route==='玩法广场'){this.play()}
    else if(this.route==='陪伴小星'){this.companion()}
    else if(this.route==='装扮商城'){this.shop()}
    else if(this.route==='沙盘'){this.sand()}
    else if(this.route==='倾诉'){this.consult(false)}
    else if(this.route==='文章收藏'){this.collections()}
    else if(this.route==='档案'){this.archives()}
    else if(this.route==='编辑档案'){this.form()}
    else if(this.route==='选择城市'||this.route==='选择人格'){this.chooser()}
    else if(this.route==='记录详情'){this.readNote()}
    else if(this.route==='全部记录'){this.history()}
    else if(this.route==='每日签到'){this.checkIn()}
    else if(this.route==='搜索'){this.search()}
    else if(this.route==='星空小课'){this.reader()}
    else if(this.route==='知识库'){
      ForEach(GUIDES,(q:string,i:number)=>{this.guideItem(i)})
    } else if(this.route==='关于源道'){this.about()}
  }
  @Builder
  detail(){
    Column(){
      Row(){
        Button({type:ButtonType.Circle}){
          SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(19).fontColor([INK])
        }.width(40).height(40).backgroundColor('#BFFFFFFF').onClick(()=>this.pop()).accessibilityText('返回')
        Text(this.route==='编辑档案'&&this.editId===-1?'新建档案':this.route).headline(19).layoutWeight(1).textAlign(TextAlign.Center)
        Button({type:ButtonType.Circle}){
          SymbolGlyph($r('sys.symbol.xmark')).fontSize(16).fontColor([INK])
        }.width(40).height(40).backgroundColor('#AFFFFFFF').onClick(()=>{this.stack=[];this.pop()}).accessibilityText('关闭')
      }.width('100%').height(58).constraintSize({maxWidth:576}).padding({left:16,right:16})
      Scroll(this.detailScroll){
        Column({space:14}){
          this.pageBody()
        }.constraintSize({maxWidth:576}).width('100%').padding({left:16,right:16,top:8,bottom:55})
      }.width('100%').layoutWeight(1).align(Alignment.Top).edgeEffect(EdgeEffect.Spring).scrollBar(BarState.Off)
    }.width('100%').height('100%').padding({top:this.top})
    .linearGradient({angle:165,colors:[[(this.route==='合盘'||this.route==='塔罗')?'#E7DAFF':'#B6F2FC',0],
      ['#F2F7FC',0.48],['#F2EFFD',1]]})
    .transition(TransitionEffect.translate({y:36}).combine(TransitionEffect.OPACITY))
  }
  @Builder
  tabLabel(i:number){
    Stack(){
      if(this.tab===i&&i!==2) {
        Row().height(45).width('94%').borderRadius(24)
          .linearGradient({angle:155,colors:[['#8071E8F9',0],['#3393BFFF',1]]})
          .border({color:'#AAFFFFFF',width:0.9})
          .geometryTransition('tabLight', { follow: true })
      }
      Column({space:1}){
        Image(this.tab===i?NAV_ON[i]:NAV_OFF[i]).width(i===2?44:22).height(i===2?44:22)
          .objectFit(ImageFit.Contain).opacity(this.tab===i?1:0.78)
          .scale({x:this.tab===i?1.09:1,y:this.tab===i?1.09:1})
        if(i!==2){Text(NAV[i]).fontSize(11).fontColor(this.tab===i?'#005B70':SOFT)
          .fontWeight(this.tab===i?FontWeight.Bold:FontWeight.Medium)}
      }.justifyContent(FlexAlign.Center).height(46)
    }.width('100%').height(51).accessibilityText(NAV[i])
  }
  build(){
    Stack({alignContent:Alignment.Top}){
      Image($r('app.media.home_new_bg')).width('100%').height(310).objectFit(ImageFit.Fill).opacity(0.4)
      Tabs({barPosition:BarPosition.End,controller:this.tabs}){
        ForEach(NAV,(name:string,i:number)=>{
          TabContent(){this.content(i)}
            .tabBar(this.tabLabel(i))
        })
      }.width('100%').height('100%').barOverlap(true).vertical(false).barHeight(61)
      .barFloatingStyle({systemMaterial:this.motion?this.glass:this.quiet,barSideMargin:14,barBottomMargin:24,maskColor:'#99F4F8FE'})
      .animationDuration(this.motion?270:0).onChange((i:number)=>{this.animate(()=>{this.tab=i})})
      if(this.route!==''){this.detail()}
    }.width('100%').height('100%').linearGradient({angle:157,colors:[[this.palettes[this.theme],0],['#F5FAFE',0.42],['#F1F6FB',0.69],['#F1F6FB',1]]})
  }
}
