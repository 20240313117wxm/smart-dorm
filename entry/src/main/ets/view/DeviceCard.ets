// ============================================================
// view/DeviceCard.ets
// 自定义设备卡片组件：展示设备名称、位置与开关状态，支持手动切换
// ============================================================

@Component
export default struct DeviceCard {
  @Prop name: string = ''
  @Prop location: string = ''
  @Prop on: boolean = false
  onToggle: () => void = () => {}

  build() {
    Row() {
      Column() {
        Text(this.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Text(`位置：${this.location}`)
          .fontSize(13)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Text(this.on ? '已开启' : '已关闭')
        .fontColor(this.on ? '#2E7D32' : '#999999')

      Button(this.on ? '关闭' : '开启')
        .margin({ left: 12 })
        .onClick(() => this.onToggle())
    }
    .padding(14)
    .borderRadius(12)
    .backgroundColor('#F5F7FA')
    .width('100%')
  }
}
