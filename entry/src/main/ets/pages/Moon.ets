// Orthographic projection. At each y, the terminator is a scaled half ellipse.
@Component
export struct Moon {
  @Prop phase: number
  private g: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true))

  draw():void {
    const c=this.g
    const x=c.width/2
    const y=c.height/2
    const r=Math.min(x,y)-7
    const direction=this.phase<180?1:-1
    const extent=Math.cos(this.phase*Math.PI/180)
    c.clearRect(0,0,c.width,c.height)
    const shadow=c.createRadialGradient(x-r*0.4,y-r*0.5,1,x,y,r)
    shadow.addColorStop(0,'#555992')
    shadow.addColorStop(1,'#222D5A')
    c.fillStyle=shadow
    c.beginPath()
    c.arc(x,y,r,0,Math.PI*2)
    c.fill()
    const light=c.createRadialGradient(x+r*0.2,y-r*0.25,1,x,y,r)
    light.addColorStop(0,'#FFFDF2')
    light.addColorStop(0.78,'#FFEAB0')
    light.addColorStop(1,'#FFC875')
    c.fillStyle=light
    c.beginPath()
    c.moveTo(x,y-r)
    for(let i=0;i<=180;i++){
      const t=i*Math.PI/180
      c.lineTo(x+direction*r*Math.sin(t),y-r*Math.cos(t))
    }
    for(let j=180;j>=0;j--){
      const t=j*Math.PI/180
      c.lineTo(x+direction*r*Math.sin(t)*extent,y-r*Math.cos(t))
    }
    c.closePath()
    c.fill()
    const spots:number[][]=[[-0.52,-0.23,0.14],[0.38,0.48,0.18],[0.56,0.21,0.09],[0.12,-0.35,0.22],
      [-0.35,0.6,0.09],[-0.56,0.12,0.2],[0.33,-0.61,0.07]]
    spots.forEach(v=>{
      c.beginPath()
      c.fillStyle='#0E734B55'
      c.arc(x+v[0]*r,y+v[1]*r,v[2]*r,0,Math.PI*2)
      c.fill()
    })
  }
  build(){
    Canvas(this.g).width(108).height(108).onReady(()=>this.draw())
  }
}
