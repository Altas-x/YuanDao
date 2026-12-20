import { Person } from './engine'

export const INK = '#142D48'
export const SOFT = '#526F83'
export const TEAL = '#007E99'
export const BLUE = '#1967CE'
export const LILAC = '#754AC1'
export const COLORS = ['#0BAAC2', '#9071EB', '#F49B55', '#E47398']
export const LABELS = ['感情', '学业事业', '财富', '生活']
export const LUCK = ['湖蓝', '藤紫', '月白', '松绿', '琥珀', '莓红']
export const FLOWERS = ['勿忘我', '紫罗兰', '百合', '茉莉', '向日葵', '玫瑰']
export const GEMS = ['蓝宝石', '紫水晶', '珍珠', '祖母绿', '黄玉', '红宝石']
export const FOOD = ['咖啡', '巧克力', '牛奶', '苹果', '面包', '饺子']
export const GEM_ART: Resource[] = [$r('app.media.sapphire'), $r('app.media.amethyst'), $r('app.media.pearl'),
  $r('app.media.emerald'), $r('app.media.topaz'), $r('app.media.ruby')]
export const FOOD_ART: Resource[] = [$r('app.media.coffee'), $r('app.media.chocolate'), $r('app.media.milk'),
  $r('app.media.apple'), $r('app.media.bread'), $r('app.media.dumpling')]
export const FLOWER_ART: Resource[] = [$r('app.media.forget_me_not'), $r('app.media.violet'), $r('app.media.lily'),
  $r('app.media.jasmine'), $r('app.media.sunflower'), $r('app.media.rose')]
export const MOODS = ['开心', '心动', '振奋', '平静', '好奇', '焦虑', '疲惫', '期待', '难过', '生气']
export const FACES: Resource[] = [$r('app.media.mood_1'), $r('app.media.mood_2'), $r('app.media.mood_3'),
  $r('app.media.mood_4'), $r('app.media.mood_5'), $r('app.media.mood_6'), $r('app.media.mood_7'),
  $r('app.media.mood_8'), $r('app.media.mood_9'), $r('app.media.mood_10')]
export const NAV = ['首页', '消息', '问', '在线', '我的']
export const NAV_OFF: Resource[] = [$r('app.media.main_home_normal'), $r('app.media.main_message_normal'),
  $r('app.media.main_bottom_nav_ask_icon'), $r('app.media.main_live_normal'), $r('app.media.main_mine_normal')]
export const NAV_ON: Resource[] = [$r('app.media.main_home_selected'), $r('app.media.main_message_select'),
  $r('app.media.main_bottom_nav_ask_icon'), $r('app.media.main_live_selected'), $r('app.media.main_mine_selected')]
export const TOOLS = ['星盘', '八字', '合盘', '塔罗', '星骰', '人格测试', '心情日记', '星历', '运势', '档案','星座','沙盘','陪伴小星','装扮商城','倾诉','玩法广场','更多']
export const ICONS: Resource[] = [$r('app.media.xc_bottom_chart'), $r('app.media.xc_bottom_bz'),
  $r('app.media.main_home_hepan_icon'), $r('app.media.xc_bottom_tarot3'), $r('app.media.xc_bottom_dice'),
  $r('app.media.main_home_mbti_icon'), $r('app.media.mood_diary'), $r('app.media.main_find_selected'),
  $r('app.media.main_home_selected'), $r('app.media.main_mine_selected'),
  $r('app.media.guide_constellation_icon'),$r('app.media.xc_bottom_sand_table'),$r('app.media.home_tools_elf'),
  $r('app.media.cecem_star_shop_icon'),$r('app.media.live_square_xls'),$r('app.media.live_square_xt'),$r('app.media.main_home_add_icon')]
export const CAPTIONS=['星盘','八字','缘分合盘','塔罗','星骰','I人E人','心情日记','星历','运势','档案','星座','沙盘','陪伴小星','商城','倾诉','玩法广场','更多']
export const DEFAULTS=[5,10,0,2,11,12,13,14,15]
export const FIGURES:Resource[]=[ICONS[5],$r('app.media.hp_reading_personality_enfj'),
  $r('app.media.hp_reading_personality_enfp'),
  $r('app.media.hp_reading_personality_entj'),
  $r('app.media.hp_reading_personality_entp'),
  $r('app.media.hp_reading_personality_esfj_figure_native'),
  $r('app.media.hp_reading_personality_esfp'),
  $r('app.media.hp_reading_personality_estj'),
  $r('app.media.hp_reading_personality_estp'),
  $r('app.media.hp_reading_personality_infj'),
  $r('app.media.hp_reading_personality_infp'),
  $r('app.media.hp_reading_personality_intj'),
  $r('app.media.hp_reading_personality_intp'),
  $r('app.media.hp_reading_personality_isfj'),
  $r('app.media.hp_reading_personality_isfp'),
  $r('app.media.hp_reading_personality_istj'),
  $r('app.media.hp_reading_personality_istp_figure_native')]
export const TYPES = ['未设置','ENFJ','ENFP','ENTJ','ENTP','ESFJ','ESFP','ESTJ','ESTP','INFJ','INFP','INTJ','INTP','ISFJ','ISFP','ISTJ','ISTP']
export const GROUPS = ['亲密','家人','朋友','合作']
export const DEMO: Person = {id:0,name:'示例档案',day:'2000-01-01',time:'12:00',city:'北京市',type:''}
export const QUIZ: string[][] = [
  ['忙碌一周，你更想怎样度过周五晚上？','约几位朋友吃饭','留一段独处的时间'],
  ['第一次学做一道菜，你会先看什么？','食材分量和详细步骤','风味搭配与变化空间'],
  ['朋友纠结要不要搬家，你的第一反应是？','一起列出成本和利弊','先听听对方的心情'],
  ['去一个陌生的城市旅行，你喜欢？','提前排好每天的路线','到了再看哪里有趣'],
  ['有了一个模糊的点子时，你通常会？','边讨论边完善它','先在脑中想出个大概'],
  ['看完一场电影，你更常和人聊起？','一个特别真实的镜头','故事背后的隐喻'],
  ['团队遇到分歧，你更愿意优先确认？','哪种方案更符合目标','大家的顾虑有没有被听见'],
  ['面对一个月后才交的项目，你倾向于？','拆分任务，按节点推进','保留余地，跟着进展调整'],
  ['刚到新环境时，你更经常？','主动认识身边的人','等熟悉之后慢慢交流'],
  ['复述一段经历时，你喜欢从哪里开始？','当时发生了哪些事情','这件事给了我什么启发'],
  ['给同伴提建议时，你会更注意？','把原因和依据讲清楚','对方听完会有什么感受'],
  ['临时取消了原定的活动，你会？','尽快安排另一件事','享受突然多出的空闲']
]
export const TRAITS = ['交流中梳理想法','独处时恢复精力','关注细节和经验','喜欢探索可能性','看重逻辑与一致性','在意感受和关系','偏好有计划的生活','愿意保留灵活空间']
export function result(answers:number[]): string {
  let code = ''
  for (let i=0;i<4;i++) {
    const side = answers[i]+answers[i+4]+answers[i+8]>=2 ? 1 : 0
    code += 'EISNTFJP'.charAt(i*2+side)
  }
  return code
}
export const GUIDES = ['太阳、月亮和上升有什么不同？','如何读懂星盘里的相位？','合盘里可以看见什么？','抽到逆位意味着什么？','八字为什么需要出生时间？','人格测试为什么会变？']
export const DETAILS = [
  '太阳常用来谈个人目标，月亮常与情绪体验相联系。上升点是出生时东方地平线与黄道的交点，随出生地和时间改变。打开星盘，看看三个位置分别落在哪个星座。',
  '从地球看，两颗星体的黄经会形成一个夹角。源道列出合相、六合、刑、拱和冲，分别对应 0°、60°、90°、120° 和 180°。容许度表示实际夹角与目标角度的偏差。',
  '先选两份档案，比较双方日月等星体的位置。你也可以分别完成性格小测，看看自己和对方在计划、交流、做决定时有哪些不同。把结果当作开启对话的话题。',
  '朝向相反的牌称为逆位。阅读时可以试着想，这个主题在哪些地方被忽略了？牌面是一种联想的起点，做重要决定时请回到现实中的信息。',
  '四柱依次是年、月、日和时。每柱包含一个天干和一个地支。源道使用北京时间排盘，未作真太阳时修正，边界时刻的结果可能与其他排盘方式有差别。',
  '十二道小题只记录这次选择。换了环境、心情或角色，你的偏好也可能变化。可以隔一段时间再答，看看哪些维度最稳定。'
]
export const GUIDE_TO = ['星盘','星盘','合盘','塔罗','八字','人格测试']
export interface Note { id:number; owner:number; kind:string; title:string; body:string; day:string; icon:number }
export interface Vault { people:Person[]; active:number; notes:Note[]; checks:string[]; likes:number[]; motion:boolean; shortcuts?:number[]; theme?:number }
