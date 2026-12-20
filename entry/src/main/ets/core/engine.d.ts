export interface Person { id: number; name: string; day: string; time: string; city: string; type: string }
export interface Aspect { i: number; j: number; word: string; orb: number }
export interface Sky { points: number[]; names: string[]; houses: number[]; aspects: Aspect[]; sign: number; lat: number; lon: number }
export interface Fortune { day: string; score: number; scores: number[]; title: string; tip: string; lucky: number; number: number; phase: string; elongation: number; light: number; moon: string }
export interface CalendarInfo { date: string; term: string; gan: string; suit: string; avoid: string; motto: string; author: string; opus: string; name: string }
export interface Columns { four: string[]; elements: string[]; sound: string[]; lunar: string; zodiac: string; counts: number[] }
export interface PairText {title:string;detail:string;question:string}
export interface Pair { title:string; texts:PairText[]; details:string[] }
export interface Drawn {id:number;down:boolean;title:string;tags:string;text:string}
export interface Die {title:string;text:string}
export const signs: string[]
export const planets: string[]
export function today(): string
export function shift(day:string,n:number): string
export function cities(part:string): string[]
export function signOf(a:number): number
export function format(a:number): string
export function chart(p:Person): Sky
export function forecast(c:Sky,day:string):Fortune
export function calendar(day:string):CalendarInfo
export function pillars(p:Person):Columns
export function pairing(a:Sky,b:Sky,p:Person,q:Person,rel:number):Pair
export function draw(n:number):Drawn[]
export function dice():Die[]
