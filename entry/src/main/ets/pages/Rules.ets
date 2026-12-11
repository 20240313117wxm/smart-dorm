// ============================================================
// pages/Rules.ets
// 规则编排页：查看规则列表、启用 / 停用、删除规则
// ============================================================
import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { Rule, SwitchAction } from '../model/Device'
import { PersistenceService } from '../service/PersistenceService'

@Entry
@Component
struct RulesPage {
  @State rules: Rule[] = []
  private persistence: PersistenceService = new PersistenceService()

  async aboutToAppear(): Promise<void> {
    await this.persistence.init(getContext(this) as common.UIAbilityContext)
    const data = await this.persistence.load()
    this.rules = data.rules
  }

  // 启用 / 停用规则
  toggleRule(id: string): void {
    this.rules = this.rules.map((r: Rule) => {
      if (r.id === id) {
        return {
          id: r.id, name: r.name, sensor: r.sensor, operator: r.operator,
          threshold: r.threshold, targetDeviceId: r.targetDeviceId,
          action: r.action, enabled: !r.enabled
        }
      }
      return r
    })
  }

  // 删除规则
  removeRule(id: string): void {
    this.rules = this.rules.filter((r: Rule) => r.id !== id)
  }

  build() {
    Column() {
      Row() {
        Text('自动化规则').fontSize(20).fontWeight(FontWeight.Bold)
        Blank()
        Button('返回').onClick(() => router.back())
      }
      .margin({ bottom: 12 })

      List({ space: 12 }) {
        ForEach(this.rules, (rule: Rule) => {
          ListItem() {
            Row() {
              Column() {
                Text(rule.name).fontSize(16).fontWeight(FontWeight.Bold)
                Text(`${rule.sensor} ${rule.operator} ${rule.threshold} → ${rule.action === SwitchAction.ON ? '开启' : '关闭'}设备`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .maxLines(1)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ right: 10 })

              Column() {
                Text(rule.enabled ? '已启用' : '已停用')
                  .fontSize(11)
                  .fontColor(rule.enabled ? '#2E7D32' : '#999999')
                Row() {
                  Button(rule.enabled ? '停用' : '启用')
                    .fontSize(12)
                    .height(30)
                    .onClick(() => this.toggleRule(rule.id))
                  Button('删除')
                    .fontSize(12)
                    .height(30)
                    .margin({ left: 6 })
                    .fontColor('#C62828')
                    .onClick(() => this.removeRule(rule.id))
                }
                .margin({ top: 4 })
              }
            }
            .padding(14)
            .borderRadius(12)
            .backgroundColor('#F5F7FA')
            .width('100%')
          }
        }, (rule: Rule) => `${rule.id}_${rule.enabled}`)
      }
      .layoutWeight(1)
    }
    .padding(16)
    .width('100%')
  }
}
