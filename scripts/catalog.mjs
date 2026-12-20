import { readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import assert from 'node:assert/strict'

const directory = process.argv[2]
const read = name => JSON.parse(readFileSync(join(directory, name + '.json'), 'utf8').replace(/^\uFEFF/, ''))
const links = name => read('common_' + name).links
const data = {
  cards: links('tarot').map(({ id, keywords, name, front, back, element, description }) =>
    ({ id, keywords, name, front, back, element, description })),
  dice: ['planet', 'star', 'place'].map(key => links('dice_' + key).map(t => t.description)),
  cities: read('ch_cities').cities
    .filter(t => t.isChinaCity && Number.isFinite(+t.lat) && Number.isFinite(+t.lon))
    .map(t => [t.cityName, +t.lat, +t.lon]),
  pairs: read('hp_overview_readings').marks,
  social: read('hp_interpret_social')
    .filter(t => t['入口'] === '人格类型')
    .map(t => [t['关系'], t['维度'], t['我方字母'], t['对方字母'], t['当前展示标题'], t['当前展示解读'], t['气泡文案']]),
  calendar: read('maya_calendar')
}
const { dayMaster, pairs, scenes, birthRules } = read('hp_interpret_readings')
const { labels, copy, lesson_house_copy } = read('hp_composite_readings')
const { stemRules, branchRules } = birthRules
const readings = { dayMaster, pairs, scenes, stemRules, branchRules, labels, main: copy.main, lesson: lesson_house_copy }
assert.equal(data.cards.length, 78)
assert.equal(data.cities.length, 342)
assert.equal(scenes.length, 320)

writeFileSync(join(directory, 'catalog.js'),
  '// Offline content indexed from the supplied APK, see SOURCES.md.\nexport default ' + JSON.stringify(data, null, 1) + '\n')
writeFileSync(join(directory, 'readings.js'), 'export default ' + JSON.stringify(readings) + '\n')
