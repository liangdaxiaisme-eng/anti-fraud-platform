import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';
import { API_BASE_URL } from '../common/Config';

interface ContentItem {
  id: number;
  title: string;
  categoryName: string;
  viewCount: number;
  status: number;
  isPinned: number;
  createdAt: string;
}

@Entry
@Component
struct AdminContentListPage {
  @State list: ContentItem[] = []
  @State isLoading: boolean = true
  @State token: string = ''

  async aboutToAppear() {
    await this.loadToken()
    this.loadData()
  }

  async loadToken() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let t = await prefs.get('token', '')
      this.token = t as string
    } catch (e) {}
  }

  async loadData() {
    this.isLoading = true
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/admin/content/list?page=1&size=50',
        {
          method: http.RequestMethod.GET,
          header: { 'Authorization': `Bearer ${this.token}` }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.list = data['content'] as ContentItem[];
        } else {
          this.showToast('加载失败: ' + (result['message'] as string))
        }
      } else {
        this.showToast('请求失败，状态码: ' + response.responseCode)
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('数据加载异常')
    } finally {
      this.isLoading = false
    }
  }

  async offlineContent(id: number) {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + `/admin/content/${id}/offline`,
        {
          method: http.RequestMethod.PUT,
          header: { 'Authorization': `Bearer ${this.token}` }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast('已下架')
          this.loadData()
        } else {
          this.showToast('操作失败: ' + (result['message'] as string))
        }
      } else {
        this.showToast('请求失败')
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('网络请求失败')
    }
  }

  async togglePin(id: number) {
    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/admin/content/' + id + '/pin',
        { method: http.RequestMethod.PUT, header: { 'Authorization': `Bearer ${this.token}` } }
      )
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast('操作成功')
          this.loadData()
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('操作失败')
    }
  }

  showToast(message: string): void {
    try {
      promptAction.showToast({ message: message, duration: 2000, bottom: 100 })
    } catch (error) {}
  }

  build() {
    Column() {
      // 头部导航与操作区
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back'))
            .width(24)
            .height(24)
            .onClick(() => router.back())
          Text('资讯内容管理')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1A1A')
        }

        // 发布新文章入口
        Text('发布资讯')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#2F54EB')
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(16)
          .onClick(() => {
            router.pushUrl({ url: 'pages/AdminContentEdit' }).catch(() => {})
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20, top: 10 })
      .justifyContent(FlexAlign.SpaceBetween)
      .backgroundColor('#FFFFFF')
      .zIndex(1)

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        Text('暂无资讯内容').fontSize(15).fontColor('#8C939D').margin({ top: 100 })
      } else {
        List({ space: 12 }) {
          ForEach(this.list, (item: ContentItem) => {
            ListItem() {
              Column({ space: 12 }) {
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1A1A1A')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')

                Row() {
                  Row({ space: 12 }) {
                    Text(item.categoryName)
                      .fontSize(12)
                      .fontColor('#2F54EB')
                      .backgroundColor('#E6F7FF')
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .borderRadius(4)
                    Text(`${item.viewCount} 浏览`)
                      .fontSize(12)
                      .fontColor('#8C939D')
                  }

                  // 操作按钮区
                  Row({ space: 16 }) {
                    Text('编辑')
                      .fontSize(14)
                      .fontColor('#1890FF')
                      .onClick(() => {
                        router.pushUrl({ url: 'pages/AdminContentEdit', params: { id: item.id } }).catch(() => {})
                      })
                    Text('下架')
                      .fontSize(14)
                      .fontColor('#FF4D4F')
                      .onClick(() => {
                        this.offlineContent(item.id)
                      })
                  }
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
            }
            .padding({ left: 16, right: 16 })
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
