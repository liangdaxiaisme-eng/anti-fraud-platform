import http from '@ohos.net.http';
import router from '@ohos.router';

interface FraudContent {
  id: number;
  title: string;
  summary: string;
  coverImage: string;
  categoryName: string;
  viewCount: number;
  createdAt: string;
}

@Component
export struct HomePage {
  @State contentList: FraudContent[] = []
  @State recommendList: FraudContent[] = []
  @State bannerList: FraudContent[] = []
  @State isLoading: boolean = true
  @State errorMessage: string = ''

  aboutToAppear() {
    this.loadData()
    this.loadRecommend()
  }


  async loadRecommend() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/content/recommend?page=1&size=5',
        { method: http.RequestMethod.GET }
      )
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>
          this.recommendList = data['content'] as FraudContent[]
        }
      }
      httpRequest.destroy()
    } catch (err) {
      // 静默失败
    }
  }

  async loadData() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/content/list?page=1&size=10',
        { method: http.RequestMethod.GET, connectTimeout: 5000, readTimeout: 5000 }
      )
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.contentList = data['content'] as FraudContent[];
          this.bannerList = this.contentList.slice(0, 3)
        } else {
          this.errorMessage = result['message'] as string
        }
      } else {
        this.errorMessage = '请求失败'
      }
      httpRequest.destroy()
    } catch (err) {
      this.errorMessage = '网络连接异常'
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 高级感头部排版
      Row() {
        Column() {
          Text('防诈先锋')
            .fontSize(28)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#1A1A1A')
          Text('守护你的数字财产安全')
            .fontSize(14)
            .fontColor('#8C939D')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 20, bottom: 12 })
      .backgroundColor('#FFFFFF')

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.errorMessage !== '' || this.contentList.length === 0) {
        Column({ space: 16 }) {
          Image($r('app.media.empty')).width(120).height(120).opacity(0.5) // 需要一个缺省图
          Text(this.errorMessage || '暂无资讯').fontSize(15).fontColor('#8C939D')
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 轮播图升级
            Swiper() {
              ForEach(this.bannerList, (item: FraudContent) => {
                Stack({ alignContent: Alignment.BottomStart }) {
                  Image(item.coverImage)
                    .width('100%')
                    .height(180)
                    .objectFit(ImageFit.Cover)

                  // 底部黑色渐变遮罩，保证白字永远清晰
                  Column()
                    .width('100%')
                    .height('50%')
                    .linearGradient({
                      direction: GradientDirection.Bottom,
                      colors: [['rgba(0,0,0,0)', 0.0], ['rgba(0,0,0,0.8)', 1.0]]
                    })

                  Text(item.title)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                    .padding({ left: 20, right: 20, bottom: 20 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .borderRadius(16)
                .clip(true)
              })
            }
            .autoPlay(true)
            .interval(4000)
            .indicator(Indicator.dot().itemWidth(6).selectedItemWidth(16).selectedColor('#FFFFFF'))
            .width('100%')
            .height(180)
            .padding({ left: 20, right: 20 })
            .margin({ top: 12, bottom: 24 })

            // 列表升级
            List({ space: 16 }) {
              ForEach(this.contentList, (item: FraudContent) => {
                ListItem() {
                  Row({ space: 16 }) {
                    Column({ space: 8 }) {
                      Text(item.title)
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#1A1A1A')
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Text(item.summary)
                        .fontSize(13)
                        .fontColor('#8C939D')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Row({ space: 12 }) {
                        Text(item.categoryName)
                          .fontSize(11)
                          .fontColor('#2F54EB')
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .backgroundColor('#F0F5FF')
                          .borderRadius(4)

                        Text(item.viewCount + ' 浏览')
                          .fontSize(11)
                          .fontColor('#B0B8C8')
                      }
                      .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)

                    Image(item.coverImage)
                      .width(100)
                      .height(75) // 4:3 比例
                      .objectFit(ImageFit.Cover)
                      .borderRadius(8)
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(16)
                  .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 }) // 极柔和的弥散阴影
                }
                .padding({ left: 20, right: 20 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/ContentDetail', params: { id: item.id } }).catch(()=>{})
                })
              })
            }
          }
          .padding({ bottom: 40 })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}