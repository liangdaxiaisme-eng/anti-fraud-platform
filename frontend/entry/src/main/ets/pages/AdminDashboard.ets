import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct AdminDashboardPage {

  build() {
    Column() {
      // 头部导航
      Row() {
        Image($r('app.media.back'))
          .width(24)
          .height(24)
          .onClick(() => router.back())

        Text('系统管理中心')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, top: 10 })
      .backgroundColor('#FFFFFF')
      .zIndex(1)

      Scroll() {
        Column({ space: 20 }) {
          // 数据看板卡片
          Column({ space: 16 }) {
            Text('运行数据')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A1A1A')
              .width('100%')

            Row() {
              this.DataStat('总用户', '128', '#2F54EB')
              this.DataStat('防诈资讯', '45', '#52C41A')
              this.DataStat('未读反馈', '3', '#FF4D4F')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 })

          // 功能模块网格
          Column({ space: 16 }) {
            Text('模块管理')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A1A1A')
              .width('100%')

            Grid() {
              GridItem() {
                this.ModuleIcon('资讯管理', '#E6F7FF', '#1890FF', (): void => { router.pushUrl({ url: 'pages/AdminContentList' }).catch(()=>{}) })
              }
              GridItem() {
                this.ModuleIcon('分类管理', '#F6FFED', '#52C41A', (): void => { router.pushUrl({ url: 'pages/AdminCategoryList' }).catch(()=>{}) })
              }
              GridItem() {
                this.ModuleIcon('用户管理', '#FFF0F6', '#EB2F96', (): void => { router.pushUrl({ url: 'pages/AdminUserList' }).catch(()=>{}) })
              }
              GridItem() {
                this.ModuleIcon('反馈处理', '#FFF2E8', '#FA541C', (): void => { router.pushUrl({ url: 'pages/AdminFeedbackList' }).catch(()=>{}) })
              }
              GridItem() {
                this.ModuleIcon('知识库管理', '#F9F0FF', '#722ED1', (): void => { router.pushUrl({ url: 'pages/AdminKnowledgeList' }).catch(()=>{}) })
              }
            }
            .columnsTemplate('1fr 1fr')
            .rowsGap(16)
            .columnsGap(16)
            .height(280)
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 })
        }
        .padding(20)
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  // 核心修复：加入 try-catch 消除抛出异常的警告
  showToast(message: string): void {
    try {
      promptAction.showToast({
        message: message,
        duration: 2000,
        bottom: 100
      });
    } catch (error) {
      console.error('Toast Error: ' + JSON.stringify(error));
    }
  }

  @Builder DataStat(title: string, value: string, color: string) {
    Column({ space: 8 }) {
      Text(value).fontSize(24).fontWeight(FontWeight.Bolder).fontColor(color)
      Text(title).fontSize(13).fontColor('#8C939D')
    }
  }

  @Builder ModuleIcon(title: string, bgColor: string, textColor: string, onClickAction: () => void) {
    Column() {
      Text(title).fontSize(15).fontWeight(FontWeight.Medium).fontColor(textColor)
    }
    .width('100%')
    .height(80)
    .backgroundColor(bgColor)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .onClick(onClickAction)
    .animation({ duration: 150 })
  }
}