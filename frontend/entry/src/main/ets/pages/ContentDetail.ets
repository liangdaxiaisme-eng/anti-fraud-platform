import http from '@ohos.net.http';
import router from '@ohos.router';

@Entry
@Component
struct ContentDetailPage {
  @State content: Record<string, Object> = {}
  @State isLoading: boolean = true
  private contentId: number = 0

  aboutToAppear() {
    let params = router.getParams() as Record<string, Object>;
    if (params && params['id']) {
      this.contentId = params['id'] as number;
      this.loadContent()
    }
  }

  async loadContent() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(`http://10.224.50.7:8080/api/content/detail/${this.contentId}`)

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.content = result['data'] as Record<string, Object>;
        }
      }
      httpRequest.destroy()
    } catch (err) {
      console.error('加载详情失败')
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 详情页头部导航
      Row() {
        Image($r('app.media.back'))
          .width(24)
          .height(24)
          .onClick(() => router.back())

        Text('正文详情')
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

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else {
        Scroll() {
          Column() {
            // 大字号标题
            Text(this.content['title'] as string || '无标题')
              .fontSize(24)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#1A1A1A')
              .lineHeight(34)
              .width('100%')
              .margin({ bottom: 16 })

            // 元数据区域 (作者、时间、浏览量)
            Row({ space: 16 }) {
              Image($r('app.media.default_avatar')) // 可替换为官方号头像
                .width(36)
                .height(36)
                .borderRadius(18)

              Column({ space: 4 }) {
                Text((this.content['authorName'] as string) || '防诈中心')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#1A1A1A')

                Row({ space: 12 }) {
                  Text((this.content['createdAt'] as string)?.substring(0, 10) || '最新发布')
                    .fontSize(12)
                    .fontColor('#8C939D')

                  Text(`${this.content['viewCount'] as number || 0} 阅读`)
                    .fontSize(12)
                    .fontColor('#8C939D')
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding({ top: 16, bottom: 24 })
            .border({ width: { bottom: 1 }, color: '#F0F2F5' }) // 极细的分割线

            // 封面大图 (如果有的话)
            if (this.content['coverImage']) {
              Image(this.content['coverImage'] as string)
                .width('100%')
                .borderRadius(12)
                .margin({ top: 24, bottom: 24 })
            } else {
              Divider().color('transparent').margin({ top: 24 })
            }

            // 正文阅读区：放大字号、增加行高、优化字体颜色对比度
            Text(this.content['content'] as string || '暂无内容')
              .fontSize(16)
              .fontColor('#333333')
              .lineHeight(28) // 极其关键的行高设置，决定了阅读舒适度
              .letterSpacing(0.5) // 字间距微调
              .width('100%')
          }
          .padding({ left: 20, right: 20, bottom: 60 })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFFFFF')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}