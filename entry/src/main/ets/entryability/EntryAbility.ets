import { UIAbility, ConfigurationConstant } from '@kit.AbilityKit'
import { window } from '@kit.ArkUI'

export default class EntryAbility extends UIAbility {
  onCreate(): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
    } catch { console.warn('Using system color mode') }
  }
  async onWindowStageCreate(stage: window.WindowStage): Promise<void> {
    try {
      const win = stage.getMainWindowSync()
      await win.setWindowLayoutFullScreen(true)
      await win.setWindowSystemBarProperties({ statusBarContentColor: '#142B44', navigationBarContentColor: '#142B44' })
    } catch { console.warn('Using system window settings') }
    try { await stage.loadContent('pages/Index') }
    catch { console.error('Failed to load pages/Index') }
  }
}
