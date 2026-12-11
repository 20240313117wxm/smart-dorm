// ============================================================
// service/RuleEngine.ets
// 规则引擎：遍历启用规则，按环境数据进行条件匹配，生成待执行动作
// ============================================================
import {
  Device,
  Rule,
  EnvironmentState,
  SwitchAction,
  CompareOp,
  SensorType
} from '../model/Device'

// 待执行的联动动作
export interface Action {
  deviceId: string
  action: SwitchAction
}

// 根据运算符判断传感器读数是否满足阈值
function compare(sensorValue: number, op: CompareOp, threshold: number): boolean {
  switch (op) {
    case CompareOp.GT:
      return sensorValue > threshold
    case CompareOp.LT:
      return sensorValue < threshold
    case CompareOp.EQ:
      return sensorValue === threshold
    default:
      return false
  }
}

export class RuleEngine {
  /**
   * 规则匹配入口
   * @param env     当前环境状态（Mock）
   * @param devices 设备列表
   * @param rules   规则集合
   * @returns       需要执行的联动动作列表
   */
  evaluate(env: EnvironmentState, devices: Device[], rules: Rule[]): Action[] {
    const actions: Action[] = []

    for (const rule of rules) {
      // 已停用规则跳过
      if (!rule.enabled) {
        continue
      }
      // 目标设备不存在时跳过该规则
      const target = devices.find((d: Device) => d.id === rule.targetDeviceId)
      if (!target) {
        continue
      }

      // 取传感器读数：温度直接取值；是否有人转为 1/0
      const sensorValue: number = rule.sensor === SensorType.TEMPERATURE
        ? env.temperature
        : (env.occupied ? 1 : 0)

      if (compare(sensorValue, rule.operator, rule.threshold)) {
        const alreadyOn: boolean = target.on
        const shouldOn: boolean = rule.action === SwitchAction.ON
        // 状态已到位则不重复下发，避免动作抖动
        if (alreadyOn !== shouldOn) {
          actions.push({ deviceId: target.id, action: rule.action })
        }
      }
    }

    return actions
  }
}
