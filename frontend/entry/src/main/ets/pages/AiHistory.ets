import http from '@ohos.net.http';
import router from '@ohos.router';
import data_preferences from '@ohos.data.preferences';

interface AiHistory {
  id: number;
  question: string;
  answer: string;
  createdAt: string;
}

@Entry
@Component
struct AiHistoryPage {
  @State historyList: AiHistory[] = []
  @State isLoading: boolean = true

  aboutToAppear() {
    this.loadData()
  }

  async loadData() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string

      if (token === '') {
        router.replaceUrl({ url: 'pages/LoginPage' }).catch(() => {})
        return
      }

      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/ai/history?page=1&size=50',
        {
          method: http.RequestMethod.GET,
          header: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${token}`
          }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.historyList = data['content'] as AiHistory[];
        }
      }
      httpRequest.destroy()
    } catch (err) {
      console.error('加载历史记录失败')
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 现代感顶部导航
      Row() {
        Image($r('app.media.back'))
          .width(24)
          .height(24)
          .onClick(() => router.back())

        Text('AI 智询历史')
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
      } else if (this.historyList.length === 0) {
        Text('暂无智询记录').fontSize(15).fontColor('#8C939D').margin({ top: 100 })
      } else {
        List({ space: 16 }) {
          ForEach(this.historyList, (item: AiHistory) => {
            ListItem() {
              Column({ space: 16 }) {
                // 用户提问区
                Row({ space: 12 }) {
                  Text('Q')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bolder)
                    .fontColor('#2F54EB')

                  Text(item.question)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#1A1A1A')
                    .layoutWeight(1)
                }
                .alignItems(VerticalAlign.Top)
                .width('100%')

                Divider().color('#F0F2F5').strokeWidth(1)

                // AI 回答区
                Row({ space: 12 }) {
                  Text('A')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bolder)
                    .fontColor('#52C41A')

                  Text(item.answer)
                    .fontSize(15)
                    .fontColor('#333333')
                    .lineHeight(24)
                    .layoutWeight(1)
                }
                .alignItems(VerticalAlign.Top)
                .width('100%')

                // 时间戳
                Text(item.createdAt?.substring(0, 16) || '')
                  .fontSize(12)
                  .fontColor('#B0B8C8')
                  .width('100%')
                  .textAlign(TextAlign.End)
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 })
            }
            .padding({ left: 20, right: 20 })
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