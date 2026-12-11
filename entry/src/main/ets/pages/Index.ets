// ============================================================
// pages/Index.ets
// 首页：设备状态总览、环境读数展示、手动控制与规则联动
// ============================================================
import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { Device, EnvironmentState, Rule, AppData, SwitchAction } from '../model/Device'
import { RuleEngine, Action } from '../service/RuleEngine'
import { PersistenceService } from '../service/PersistenceService'

@Entry
@Component
struct Index {
  @State devices: Device[] = []
  @State rules: Rule[] = []
  @State env: EnvironmentState = { temperature: 29, humidity: 55, occupied: true, timeOfDay: 'day' }

  private engine: RuleEngine = new RuleEngine()
  private persistence: PersistenceService = new PersistenceService()

  async aboutToAppear(): Promise<void> {
    await this.loadData()
  }

  // 页面重新可见时刷新（从规则页返回后让新的规则立即生效）
  onPageShow(): void {
    this.loadData()
  }

  private async loadData(): Promise<void> {
    await this.persistence.init(getContext(this) as common.UIAbilityContext)
    const data: AppData = await this.persistence.load()
    this.devices = data.devices
    this.rules = data.rules
    this.env = data.lastEnv
    // 启动或返回本页后按已有规则联动一次
    this.applyRules()
  }

  // 规则匹配并更新设备状态
  private applyRules(): void {
    const actions: Action[] = this.engine.evaluate(this.env, this.devices, this.rules)
    this.devices = this.devices.map((d: Device) => {
      const act = actions.find((a: Action) => a.deviceId === d.id)
      if (act) {
        return { id: d.id, name: d.name, type: d.type, on: act.action === SwitchAction.ON, location: d.location }
      }
      return d
    })
    this.persist()
  }

  // 手动切换设备开关
  toggleDevice(id: string): void {
    this.devices = this.devices.map((d: Device) => {
      if (d.id === id) {
        return { id: d.id, name: d.name, type: d.type, on: !d.on, location: d.location }
      }
      return d
    })
    this.persist()
  }

  // 变更后持久化保存
  private persist(): void {
    const data: AppData = { devices: this.devices, rules: this.rules, lastEnv: this.env }
    this.persistence.save(data)
  }

  build() {
    Column() {
      // 环境读数栏（Mock 数据）
      Row() {
        Text(`温度：${this.env.temperature}℃`).fontSize(16)
        Text(`湿度：${this.env.humidity}%`).fontSize(16).margin({ left: 16 })
        Text(this.env.occupied ? '有人在寝' : '无人').fontSize(16).margin({ left: 16 })
      }
      .margin({ bottom: 12 })

      // 进入规则编排页
      Row() {
        Button('规则管理').onClick(() => router.pushUrl({ url: 'pages/Rules' }))
      }
      .margin({ bottom: 12 })
      .width('100%')

      // 设备卡片列表
      List({ space: 12 }) {
        ForEach(this.devices, (dev: Device) => {
          ListItem() {
            Row() {
              Column() {
                Text(dev.name).fontSize(18).fontWeight(FontWeight.Bold)
                Text(`位置：${dev.location}`).fontSize(13).fontColor('#666666')
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(dev.on ? '已开启' : '已关闭')
                .fontColor(dev.on ? '#2E7D32' : '#999999')

              Button(dev.on ? '关闭' : '开启')
                .margin({ left: 12 })
                .onClick(() => this.toggleDevice(dev.id))
            }
            .padding(14)
            .borderRadius(12)
            .backgroundColor('#F5F7FA')
            .width('100%')
          }
        }, (dev: Device) => `${dev.id}_${dev.on}`)
      }
      .layoutWeight(1)
    }
    .padding(16)
    .width('100%')
  }
}
