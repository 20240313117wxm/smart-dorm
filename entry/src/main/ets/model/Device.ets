// ============================================================
// model/Device.ets
// 应用核心数据模型：设备、规则、环境状态、聚合数据
// ============================================================

// 设备类型
export enum DeviceType {
  LIGHT = 'LIGHT',
  AIR_CONDITIONER = 'AIR_CONDITIONER',
  CURTAIN = 'CURTAIN',
  FAN = 'FAN'
}

// 条件比较运算符
export enum CompareOp {
  GT = '>',
  LT = '<',
  EQ = '=='
}

// 联动动作（开启 / 关闭）
export enum SwitchAction {
  ON = 'ON',
  OFF = 'OFF'
}

// 环境传感器类型
export enum SensorType {
  TEMPERATURE = 'TEMPERATURE',
  OCCUPIED = 'OCCUPIED'
}

// 一台可控设备
export interface Device {
  id: string
  name: string
  type: DeviceType
  on: boolean
  location: string
}

// 一条自动化规则：触发条件 + 联动动作
export interface Rule {
  id: string
  name: string
  sensor: SensorType
  operator: CompareOp
  threshold: number
  targetDeviceId: string
  action: SwitchAction
  enabled: boolean
}

// 最近一次环境感知读数（Mock 数据）
export interface EnvironmentState {
  temperature: number
  humidity: number
  occupied: boolean
  timeOfDay: 'day' | 'night'
}

// 应用全部业务数据的聚合根
export interface AppData {
  devices: Device[]
  rules: Rule[]
  lastEnv: EnvironmentState
}
