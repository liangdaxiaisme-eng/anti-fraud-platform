import http from '@ohos.net.http';
import router from '@ohos.router';
import data_preferences from '@ohos.data.preferences';

interface FeedbackItem {
  id: number;
  content: string;
  reply: string | null;
  createdAt: string;
}

@Entry
@Component
struct MyFeedbackPage {
  @State list: FeedbackItem[] = []
  @State isLoading: boolean = true

  async onPageShow() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string
      let httpRequest = http.createHttp()
      let response = await httpRequest.request('http://10.224.50.7:8080/api/feedback/my', {
        header: { 'Authorization': `Bearer ${token}` }
      })
      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.list = data['content'] as FeedbackItem[];
        }
      }
      httpRequest.destroy()
    } catch (err) {
      console.error('加载反馈失败')
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 头部包含右侧的新建按钮
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
          Text('我的反馈').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
        }
        Text('我要反馈')
          .fontSize(15)
          .fontColor('#2F54EB')
          .onClick(() => router.pushUrl({ url: 'pages/SubmitFeedback' }).catch(()=>{}))
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20, top: 10 })
      .justifyContent(FlexAlign.SpaceBetween)
      .backgroundColor('#FFFFFF')

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        Text('暂无反馈记录').fontSize(15).fontColor('#8C939D').margin({ top: 100 })
      } else {
        List({ space: 16 }) {
          ForEach(this.list, (item: FeedbackItem) => {
            ListItem() {
              Column({ space: 12 }) {
                Text(item.content)
                  .fontSize(16)
                  .fontColor('#1A1A1A')
                  .lineHeight(24)
                  .width('100%')

                if (item.reply) {
                  Row() {
                    Text('官方回复：' + item.reply)
                      .fontSize(14)
                      .fontColor('#52C41A') // 绿色表示已回复
                      .lineHeight(22)
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#F6FFED')
                  .borderRadius(8)
                }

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