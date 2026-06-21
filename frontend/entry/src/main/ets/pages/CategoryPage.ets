import http from '@ohos.net.http';
import router from '@ohos.router';

interface Category {
  id: number;
  name: string;
  icon: string;
}

@Component
export struct CategoryPage {
  @State categories: Category[] = []
  @State isLoading: boolean = true
  @State errorMessage: string = ''

  aboutToAppear() {
    this.loadCategories()
  }

  async loadCategories() {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/content/category/list',
        {
          method: http.RequestMethod.GET,
          header: { 'Content-Type': 'application/json' },
          connectTimeout: 5000,
          readTimeout: 5000
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.categories = result['data'] as Category[];
        } else {
          this.errorMessage = '接口返回异常：' + (result['message'] as string)
        }
      } else {
        this.errorMessage = 'HTTP请求失败，状态码：' + response.responseCode
      }
      httpRequest.destroy()
    } catch (err) {
      let errorStr = JSON.stringify(err)
      console.error('加载分类失败：' + errorStr)
      this.errorMessage = '网络通信失败，报错信息：' + errorStr
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 顶部标题
      Row() {
        Text('诈骗类型')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1890FF')
      }
      .width('100%')
      .height(60)
      .padding({ left: 20 })
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
      .zIndex(1)

      if (this.isLoading) {
        LoadingProgress().width(50).height(50).margin({ top: 100 })
      } else if (this.errorMessage !== '' || this.categories.length === 0) {
        Column({ space: 16 }) {
          Text('分类加载失败').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#333333')
          Text(this.errorMessage || '暂无分类数据').fontSize(14).fontColor('#FF4D4F').padding(20)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        // 分类网格 (核心修复区域)
        Grid() {
          ForEach(this.categories, (item: Category) => {
            GridItem() {
              Column({ space: 12 }) {
                Image(item.icon)
                  .width(44)
                  .height(44)
                  .objectFit(ImageFit.Contain) // 防止图片拉伸
                  .alt($r('app.media.logo')) // 【核心】如果网络图片挂了，显示系统自带的logo作为保底

                Text(item.name)
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .aspectRatio(1) // 【核心修复】强制宽高比 1:1，变成完美正方形，拒绝拉面！
              .justifyContent(FlexAlign.Center)
              .backgroundColor('#FFFFFF')
              .borderRadius(16) // 圆角更大更现代
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetY: 4 }) // 增加悬浮阴影
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/ContentList',
                params: { categoryId: item.id, categoryName: item.name }
              }).catch(() => {})
            })
          })
        }
        .columnsTemplate('1fr 1fr 1fr') // 保持一行三个
        .rowsGap(16)
        .columnsGap(16)
        .padding(16)
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA') // 换成更柔和的灰底，衬托卡片白
  }
}