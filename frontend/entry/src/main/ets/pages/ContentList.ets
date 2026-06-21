import http from '@ohos.net.http';
import router from '@ohos.router';

interface ContentItem {
  id: number;
  title: string;
  summary: string;
  coverImage: string;
  viewCount: number;
  createdAt: string;
  authorName: string;
}

@Entry
@Component
struct ContentListPage {
  @State list: ContentItem[] = []
  @State categoryName: string = '分类资讯'
  @State isLoading: boolean = true
  private categoryId: number = 0

  aboutToAppear() {
    let params = router.getParams() as Record<string, Object>;
    if (params) {
      if (params['categoryId']) this.categoryId = params['categoryId'] as number;
      if (params['categoryName']) this.categoryName = params['categoryName'] as string;
    }
    this.loadData()
  }

  async loadData() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        `http://10.224.50.7:8080/api/content/list?categoryId=${this.categoryId}`,
        { method: http.RequestMethod.GET, connectTimeout: 5000 }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.list = data['content'] as ContentItem[];
        }
      }
      httpRequest.destroy()
    } catch (err) {
      console.error('加载列表失败')
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 现代感顶部导航条
      Row({ space: 16 }) {
        Image($r('app.media.back')) // 确保你有返回图标，如果没有可用系统自带或文字代替
          .width(24)
          .height(24)
          .onClick(() => router.back())

        Text(this.categoryName)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20, top: 10 })
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
      .zIndex(1)

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        Column({ space: 16 }) {
          Text('该分类下暂无防诈资讯')
            .fontSize(15)
            .fontColor('#8C939D')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 卡片式列表区
        List({ space: 16 }) {
          ForEach(this.list, (item: ContentItem) => {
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
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row({ space: 12 }) {
                    Text(item.authorName || '官方发布')
                      .fontSize(11)
                      .fontColor('#2F54EB')
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .backgroundColor('#F0F5FF')
                      .borderRadius(4)

                    Text(`${item.viewCount} 浏览`)
                      .fontSize(11)
                      .fontColor('#B0B8C8')
                  }
                  .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                if (item.coverImage) {
                  Image(item.coverImage)
                    .width(100)
                    .height(75)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(8)
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 })
            }
            .padding({ left: 20, right: 20 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/ContentDetail', params: { id: item.id } }).catch(()=>{})
            })
          })
        }
        .padding({ top: 16, bottom: 40 })
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}