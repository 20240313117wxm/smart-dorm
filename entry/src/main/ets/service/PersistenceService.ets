// ============================================================
// service/PersistenceService.ets
// 本地持久化服务：基于 Preferences 保存 / 恢复设备、规则与环境数据
// ============================================================
import { common } from '@kit.AbilityKit'
import { preferences } from '@kit.ArkData'
import {
  AppData,
  Device,
  DeviceType,
  Rule,
  SensorType,
  CompareOp,
  SwitchAction
} from '../model/Device'

const STORE_NAME = 'smart_dorm_store'
const KEY_DATA = 'app_data'

export class PersistenceService {
  private pref: preferences.Preferences | null = null

  // 初始化 Preferences 存储
  async init(context: common.UIAbilityContext): Promise<void> {
    this.pref = await preferences.getPreferences(context, STORE_NAME)
  }

  // 默认初始数据（本地无记录或解析失败时回退使用）
  private defaultData(): AppData {
    const devices: Device[] = [
      { id: 'd_light', name: '照明灯', type: DeviceType.LIGHT, on: false, location: '书桌' },
      { id: 'd_ac', name: '空调', type: DeviceType.AIR_CONDITIONER, on: false, location: '墙面' },
      { id: 'd_curtain', name: '窗帘', type: DeviceType.CURTAIN, on: false, location: '窗户' },
      { id: 'd_fan', name: '风扇', type: DeviceType.FAN, on: false, location: '床头' }
    ]
    const rules: Rule[] = [
      {
        id: 'r_ac',
        name: '高温有人开空调',
        sensor: SensorType.TEMPERATURE,
        operator: CompareOp.GT,
        threshold: 28,
        targetDeviceId: 'd_ac',
        action: SwitchAction.ON,
        enabled: true
      }
    ]
    return {
      devices,
      rules,
      lastEnv: { temperature: 29, humidity: 55, occupied: true, timeOfDay: 'day' }
    }
  }

  // 写入应用数据
  async save(data: AppData): Promise<void> {
    if (!this.pref) {
      return
    }
    await this.pref.put(KEY_DATA, JSON.stringify(data))
    await this.pref.flush()
  }

  // 读取应用数据；无记录或解析失败时回退默认数据
  async load(): Promise<AppData> {
    if (!this.pref) {
      return this.defaultData()
    }
    const raw = await this.pref.get(KEY_DATA, '') as string
    if (!raw) {
      return this.defaultData()
    }
    try {
      return JSON.parse(raw) as AppData
    } catch (e) {
      return this.defaultData()
    }
  }
}
