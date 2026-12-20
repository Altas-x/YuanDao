import { Sky, signs } from '../core/engine'
import { INK, COLORS } from '../core/Content'

@Component
export struct Wheel {
  @Prop map: Sky
  @Prop selected: number
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true))
  private polar(a: number, r: number): number[] {
    const rad = Math.PI * (180 - a + this.map.points[10]) / 180
    return [this.ctx.width/2 + r*Math.cos(rad), this.ctx.height/2 + r*Math.sin(rad)]
  }
  private segment(a:number[], b:number[], tint:string, line:number):void {
    const g = this.ctx
    g.lineWidth=line
    g.beginPath()
    g.moveTo(a[0],a[1])
    g.lineTo(b[0],b[1])
    g.strokeStyle=tint
    g.stroke()
  }
  private dot(p:number[],r:number,tint:string):void {
    const g=this.ctx
    g.beginPath()
    g.arc(p[0],p[1],r,0,2*Math.PI)
    g.fillStyle=tint
    g.fill()
  }
  draw():void {
    const g = this.ctx
    const radius=Math.min(g.width,g.height)/2-3
    const mid=[g.width/2,g.height/2]
    g.clearRect(0,0,g.width,g.height)
    this.dot(mid,radius,'#D3EAF7')
    this.dot(mid,radius-1,'#F3FAFF')
    this.dot(mid,radius*0.79,'#B4D8E9')
    this.dot(mid,radius*0.79-1,'#FFFFFF')
    this.dot(mid,radius*0.50,'#E7F7FE')
    g.textAlign='center'
    g.textBaseline='middle'
    for(let i=0;i<180;i++){
      this.segment(this.polar(i*2,radius*0.79),this.polar(i*2,radius*(i%15===0?1:i%5===0?0.848:0.81)),'#93BED8',0.7)
    }
    for(let i=0;i<12;i++){
      const p=this.polar(i*30+15,radius*0.91)
      g.font='bold '+this.getUIContext().vp2px(12)+'px sans-serif'
      g.fillStyle=COLORS[(i+2)%4]
      g.fillText(signs[i],p[0],p[1])
      const h=this.polar(i*30+15,radius*0.556)
      g.fillStyle='#7195A9'
      g.font=this.getUIContext().vp2px(9)+'px sans-serif'
      g.fillText(String(1+((i-Math.floor(this.map.points[10]/30)+12)%12)),h[0],h[1])
      this.segment(this.polar(i*30,radius*0.5),this.polar(i*30,radius*0.79),'#C8E0EE',0.65)
    }
    this.map.aspects.forEach(a=>{
      const hot=this.selected===a.i||this.selected===a.j
      this.segment(this.polar(this.map.points[a.i],radius*0.49),this.polar(this.map.points[a.j],radius*0.49),
        (a.word==='冲'||a.word==='刑')?(hot?'#E7487A':'#99F586A1'):(hot?'#167ACF':'#885495EE'),hot?1.8:0.9)
    })
    const used:number[][]=[]
    for(let i=0;i<12;i++){
      const angle=this.map.points[i]
      const base=this.polar(angle,radius*0.49)
      let p=this.polar(angle,radius*0.681)
      for(let j=0;j<36&&used.some(v=>Math.hypot(v[0]-p[0],v[1]-p[1])<21);j++){
        p=this.polar(angle+Math.ceil((j+1)/2)*(j%2===0?1:-1)*8,radius*(j%3===0?0.658:0.716))
      }
      used.push(p)
      const hot=i===this.selected
      const tint=hot?'#0689B3':i>9?'#9A54CA':INK
      this.segment(base,p,hot?tint:'#AECADB',1)
      this.dot(base,2.3,tint)
      this.dot(p,hot?10.8:8.4,hot?tint:'#F1F8FF')
      g.font='bold '+this.getUIContext().vp2px(11)+'px sans-serif'
      g.fillStyle=hot?'#FFFFFF':tint
      g.fillText('日月水金火木土天海冥升顶'.charAt(i),p[0],p[1])
    }
  }
  build(){
    Canvas(this.ctx).width('100%').aspectRatio(1).onReady(()=>this.draw())
  }
}
