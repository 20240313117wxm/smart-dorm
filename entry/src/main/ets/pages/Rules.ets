// ============================================================
// pages/Rules.ets
// 规则编排页：规则列表展示、启用 / 停用、删除，以及新增规则（含参数校验）
// ============================================================
import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { Device, EnvironmentState, Rule, SwitchAction, CompareOp, SensorType, AppData } from '../model/Device'
import { PersistenceService } from '../service/PersistenceService'

@Entry
@Component
struct RulesPage {
  @State rules: Rule[] = []
  @State devices: Device[] = []
  @State showForm: boolean = false
  @State inputThreshold: string = ''
  @State targetDeviceId: string = 'd_ac'
  @State inputAction: SwitchAction = SwitchAction.ON
  @State errorMsg: string = ''

  private persistence: PersistenceService = new PersistenceService()
  private lastEnv: EnvironmentState = { temperature: 29, humidity: 55, occupied: true, timeOfDay: 'day' }

  async aboutToAppear(): Promise<void> {
    await this.persistence.init(getContext(this) as common.UIAbilityContext)
    const data: AppData = await this.persistence.load()
    this.rules = data.rules
    this.devices = data.devices
    this.lastEnv = data.lastEnv
  }

  // 变更后写回本地，保证规则修改可持久化
  private save(): void {
    const data: AppData = { devices: this.devices, rules: this.rules, lastEnv: this.lastEnv }
    this.persistence.save(data)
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
    this.save()
  }

  // 删除规则
  removeRule(id: string): void {
    this.rules = this.rules.filter((r: Rule) => r.id !== id)
    this.save()
  }

  // 新增规则：校验阈值与目标设备后才写入
  addRule(): void {
    const value = Number(this.inputThreshold)
    if (this.inputThreshold.length === 0 || Number.isNaN(value)) {
      this.errorMsg = '阈值必须填写数字'
      return
    }
    if (value <= 0 || value > 60) {
      this.errorMsg = '阈值需在 0—60℃ 之间'
      return
    }
    const target = this.devices.find((d: Device) => d.id === this.targetDeviceId)
    if (!target) {
      this.errorMsg = '请选择目标设备'
      return
    }
    const actText = this.inputAction === SwitchAction.ON ? '开启' : '关闭'
    const newRule: Rule = {
      id: 'r_' + Date.now().toString(),
      name: `高于${value}℃${actText}${target.name}`,
      sensor: SensorType.TEMPERATURE,
      operator: CompareOp.GT,
      threshold: value,
      targetDeviceId: target.id,
      action: this.inputAction,
      enabled: true
    }
    const next: Rule[] = []
    for (const r of this.rules) {
      next.push(r)
    }
    next.push(newRule)
    this.rules = next
    this.save()
    this.errorMsg = ''
    this.inputThreshold = ''
    this.showForm = false
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('自动化规则').fontSize(19).fontWeight(FontWeight.Bold)
        Blank()
        Button('新增').fontSize(13).height(32).margin({ right: 8 })
          .onClick(() => {
            this.showForm = !this.showForm
            this.errorMsg = ''
          })
        Button('返回').fontSize(13).height(32).onClick(() => router.back())
      }
      .width('100%')
      .margin({ bottom: 10 })

      // 新增规则表单
      if (this.showForm) {
        Column() {
          Text('阈值（温度，℃）').fontSize(12).fontColor('#666666').width('100%')
          TextInput({ text: this.inputThreshold, placeholder: '例如 28' })
            .type(InputType.Number)
            .height(38)
            .fontSize(14)
            .onChange((v: string) => {
              this.inputThreshold = v
            })
            .margin({ top: 4, bottom: 8 })

          Text('目标设备').fontSize(12).fontColor('#666666').width('100%')
          Row() {
            ForEach(this.devices, (d: Device) => {
              Text(d.name)
                .fontSize(12)
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                .margin({ right: 6, top: 4 })
                .borderRadius(14)
                .backgroundColor(this.targetDeviceId === d.id ? '#0A59F7' : '#ECEFF4')
                .fontColor(this.targetDeviceId === d.id ? '#FFFFFF' : '#333333')
                .onClick(() => {
                  this.targetDeviceId = d.id
                })
            }, (d: Device) => d.id)
          }
          .width('100%')

          Row() {
            Text('动作').fontSize(12).fontColor('#666666')
            Blank()
            Button('开启')
              .fontSize(12).height(30)
              .backgroundColor(this.inputAction === SwitchAction.ON ? '#0A59F7' : '#ECEFF4')
              .fontColor(this.inputAction === SwitchAction.ON ? '#FFFFFF' : '#333333')
              .onClick(() => {
                this.inputAction = SwitchAction.ON
              })
            Button('关闭')
              .fontSize(12).height(30)
              .margin({ left: 6 })
              .backgroundColor(this.inputAction === SwitchAction.OFF ? '#0A59F7' : '#ECEFF4')
              .fontColor(this.inputAction === SwitchAction.OFF ? '#FFFFFF' : '#333333')
              .onClick(() => {
                this.inputAction = SwitchAction.OFF
              })
          }
          .width('100%')
          .margin({ top: 10 })

          if (this.errorMsg.length > 0) {
            Text(this.errorMsg)
              .fontSize(12)
              .fontColor('#C62828')
              .width('100%')
              .margin({ top: 8 })
          }

          Button('保存规则')
            .width('100%')
            .height(36)
            .fontSize(14)
            .margin({ top: 10 })
            .onClick(() => this.addRule())
        }
        .padding(12)
        .borderRadius(12)
        .backgroundColor('#F0F4FF')
        .width('100%')
        .margin({ bottom: 10 })
      }

      // 规则列表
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
