import {Person,Sky} from './engine'
export interface Dialogue { title:string;first:string;next:string;hint:string }
export interface Star {star:string;value:string;house:number;tag:string}
export interface Lesson {title:string;body:string}
export interface Compare {rows:Star[];lessons:Lesson[];theme:string;masters:string[];matches:string[];dialogues:Dialogue[]}
export interface Decade {label:string;year:number;end:number;years:string[]}
export interface Flow {grid:string[][];start:string;decades:Decade[]}
export interface Zodiac {title:string;element:string;ruler:string;profile:string;tip:string}
export function periods(p:Person,sex:number):Flow
export function compare(a:Sky,b:Sky,p:Person,q:Person,mode:number):Compare
export function zodiac(i:number):Zodiac
export function reply(p:Person,question:string,tool:number,detail:boolean):string
