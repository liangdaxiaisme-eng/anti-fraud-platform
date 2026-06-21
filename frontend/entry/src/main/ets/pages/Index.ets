import router from '@ohos.router';
import { HomePage } from './HomePage';
import { CategoryPage } from './CategoryPage';
import { AiChatPage } from './AiChatPage';
import { MinePage } from './MinePage';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0

  build() {
    Column() {
      // 内容区域直通顶部，取消突兀的蓝色Header，交由各个子页面自行控制头部
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.TabBuilder('探索', 0, $r('app.media.home')))

        TabContent() {
          CategoryPage()
        }
        .tabBar(this.TabBuilder('分类', 1, $r('app.media.category')))

        TabContent() {
          AiChatPage()
        }
        .tabBar(this.TabBuilder('AI智询', 2, $r('app.media.ai')))

        TabContent() {
          MinePage()
        }
        .tabBar(this.TabBuilder('我的', 3, $r('app.media.mine')))
      }
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .barWidth('100%')
      .barHeight(60) // 增加触控区域高度
      .margin({ bottom: -10 }) // 避让底部小白条
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder TabBuilder(title: string, index: number, icon: Resource) {
    Column() {
      Image(icon)
        .width(26)
        .height(26)
        .fillColor(this.currentIndex === index ? '#2F54EB' : '#B0B8C8') // 采用更高级的群青蓝
        .animation({ duration: 200 }) // 增加点击时的状态过渡动画

      Text(title)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.currentIndex === index ? '#2F54EB' : '#B0B8C8')
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}