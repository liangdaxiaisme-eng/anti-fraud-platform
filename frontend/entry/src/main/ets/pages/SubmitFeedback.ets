import http from '@ohos.net.http';
import router from '@ohos.router';
import data_preferences from '@ohos.data.preferences';

@Entry
@Component
struct SubmitFeedbackPage {
  @State content: string = ''
  @State isSubmitting: boolean = false

  async submit() {
    if (this.content.trim() === '') return
    this.isSubmitting = true

    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string
      let httpRequest = http.createHttp()
      await httpRequest.request('http://10.224.50.7:8080/api/feedback/submit', {
        method: http.RequestMethod.POST,
        header: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
        extraData: JSON.stringify({ content: this.content })
      })
      httpRequest.destroy()
      router.back()
    } catch (err) {
      console.error('提交失败')
    } finally {
      this.isSubmitting = false
    }
  }

  build() {
    Column() {
      // 头部
      Row() {
        Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
        Text('意见反馈').fontSize(18).fontWeight(FontWeight.Bold).margin({ left: 16 })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, top: 10 })
      .backgroundColor('#FFFFFF')
      .zIndex(1)

      Column() {
        Text('您遇到的问题或建议')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1A1A1A')
          .width('100%')
          .margin({ bottom: 12 })

        // 多行文本框
        TextArea({ placeholder: '请详细描述您的问题，以便我们更好地为您解决...', text: this.content })
          .width('100%')
          .height(200)
          .backgroundColor('#F7F8FA')
          .borderRadius(12)
          .padding(16)
          .fontSize(15)
          .onChange((v) => this.content = v)

        Button(this.isSubmitting ? '提交中...' : '提交反馈')
          .width('100%')
          .height(48)
          .backgroundColor(this.content.trim() === '' ? '#D9D9D9' : '#2F54EB')
          .borderRadius(24)
          .fontSize(16)
          .margin({ top: 32 })
          .onClick(() => this.submit())
      }
      .padding(20)
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}