import assert from 'node:assert/strict'
import * as core from '../entry/src/main/ets/core/engine.js'
import data from '../entry/src/main/ets/core/catalog.js'
import { existsSync } from 'node:fs'
const birth = {id:1, name:'示例', day:'2000-01-01', time:'12:00', city:'北京市', type:'INTJ'}
const sky = core.chart(birth)
assert.equal(sky.points.length,12)
assert.equal(core.signs[sky.sign],'摩羯')
assert.ok(Math.abs(sky.points[0]-280.029)<0.002)
assert.ok(Math.abs(sky.points[10]-11.135)<0.02)
assert.equal(sky.houses[10],1)
assert.deepEqual(core.pillars(birth).four,['己卯','丙子','戊午','戊午'])
assert.equal(core.shift('2024-03-01',-1),'2024-02-29')
assert.equal(core.shift('2024-12-31',1),'2025-01-01')
assert.equal(core.calendar('2024-02-10').date,'二〇二四年正月初一')
assert.equal(data.cities.length,342)
for(const [city] of data.cities){
  const c=core.chart({...birth,city})
  assert.ok(c.points.every(x=>x>=0 && x<360))
  assert.ok(c.houses.every(h=>h>0 && h<=12))
}
for(let i=0;i<366;i++){
  const day=core.shift('2024-01-01',i)
  const r=core.forecast(sky,day)
  assert.ok(r.light>=0&&r.light<=100&&r.scores.every(x=>x>=0&&x<=100))
  assert.ok(r.lucky>=0&&r.lucky<=5)
  const c=core.calendar(day)
  assert.ok(c.date&&c.author&&c.suit&&c.avoid&&c.motto,day)
}
assert.equal(data.cards.length,78)
for(const [i,t] of data.cards.entries()){
  assert.ok(t.id===i && t.name && t.front && t.back)
  assert.ok(existsSync(new URL('../entry/src/main/resources/base/media/tarot_upright_'+String(i).padStart(2,'0')+'.webp',import.meta.url)))
}
for(let i=0;i<250;i++) {
  const spread=core.draw(3)
  assert.equal(new Set(spread.map(c=>c.id)).size,3)
  const dice=core.dice()
  assert.equal(dice.length,3)
  assert.ok(dice.every(x=>x.title&&x.text))
}
for(let a=0;a<12;a++)for(let b=0;b<12;b++)for(let rel=0;rel<4;rel++) {
  const p=core.pairing({...sky,sign:a},{...sky,sign:b},birth,{...birth,type:'ENFP'},rel)
  assert.ok(p.title)
  assert.equal(p.texts.length,4)
}
console.log('PASS · 342 cities · 366 dates · 78 cards · 250 draws & dice rolls · 576 pairings')

import * as x from '../entry/src/main/ets/core/extended.js'
import db from '../entry/src/main/ets/core/readings.js'
assert.equal(x.midpoint(350,10),0)
assert.equal(x.midpoint(10,350),0)
const types=Object.keys(db.pairs['亲密']).filter(v=>v.slice(0,4)===v.slice(4)).map(t=>t.slice(4))
assert.equal(types.length,16)
for(let i=0;i<4;i++){
 for(const a of types)for(const b of types){
   const items=x.scenes(a,b,i)
   assert.equal(items.length,6)
   assert.ok(items.every(v=>v.title&&v.first&&v.next&&v.hint))
 }
 for(const delta of [0,1,2,3,4,5,6,7,8,9,10,11]){
   const p={...birth,day:'1996-'+String(delta+1).padStart(2,'0')+'-18',type:'INFP'}
   const c=x.compare(sky,core.chart(p),birth,p,i)
   assert.ok(c.theme&&c.rows.length===10&&c.lessons.length===3)
   assert.ok(c.rows.every(r=>r.tag&&r.house>=1&&r.house<=12))
   assert.ok(c.lessons.every(l=>l.body&&!l.body.includes('undefined')))
   assert.ok(x.zodiac(delta).profile)
   for(const sex of [0,1]){
     const f=x.periods(p,sex)
     assert.equal(f.grid.length,5)
     assert.ok(f.decades.length===9&&f.decades.every(d=>d.years.length===10))
   }
 }
 for(const q of ['恋爱','朋友','下周财富','学习','烦恼','自我'])assert.ok(!x.reply(birth,q,i,true).includes('undefined'))
}
console.log('PASS · 1024 personality matches · 48 composite readings · 96 timelines · 24 local Q&As')
