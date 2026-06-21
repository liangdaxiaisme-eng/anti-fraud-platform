import router from '@ohos.router';
import http from '@ohos.net.http';

@Entry
@Component
struct RegisterPage {
  @State username: string = ''
  @State nickname: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State phone: string = ''
  @State email: string = ''
  @State profession: string = ''

  @State isLoading: boolean = false
  @State errorMessage: string = ''

  async register() {
    if (!this.username || !this.password || !this.nickname) {
      this.errorMessage = '用户名、昵称和密码为必填项'
      return
    }

    if (this.password !== this.confirmPassword) {
      this.errorMessage = '两次输入的密码不一致'
      return
    }

    this.isLoading = true
    this.errorMessage = ''

    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/auth/register',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            username: this.username,
            password: this.password,
            nickname: this.nickname,
            phone: this.phone,
            email: this.email,
            profession: this.profession
          })
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          router.back()
        } else {
          this.errorMessage = result['message'] as string
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.errorMessage = '网络连接失败，请检查网络设置'
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 顶部返回导航
      Row() {
        Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
      }
      .width('100%')
      .height(60)
      .padding({ top: 10 })

      Scroll() {
        Column() {
          Column({ space: 8 }) {
            Text('完善账号信息')
              .fontSize(32)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#1A1A1A')
            Text('填写以下信息以完成注册，带 * 为必填项')
              .fontSize(14)
              .fontColor('#8C939D')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 20, bottom: 32 })

          Column({ space: 16 }) {
            TextInput({ placeholder: '* 用户名 (用于登录)', text: this.username })
              .width('100%')
              .height(52)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.username = v)

            TextInput({ placeholder: '* 显示昵称', text: this.nickname })
              .width('100%')
              .height(52)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.nickname = v)

            TextInput({ placeholder: '* 请设置密码', text: this.password })
              .width('100%')
              .height(52)
              .type(InputType.Password)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.password = v)

            TextInput({ placeholder: '* 请再次输入密码', text: this.confirmPassword })
              .width('100%')
              .height(52)
              .type(InputType.Password)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.confirmPassword = v)

            TextInput({ placeholder: '手机号码 (选填)', text: this.phone })
              .width('100%')
              .height(52)
              .type(InputType.PhoneNumber)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.phone = v)

            TextInput({ placeholder: '电子邮箱 (选填)', text: this.email })
              .width('100%')
              .height(52)
              .type(InputType.Email)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.email = v)

            TextInput({ placeholder: '您的职业 (选填)', text: this.profession })
              .width('100%')
              .height(52)
              .backgroundColor('#F0F2F5')
              .borderRadius(12)
              .onChange((v) => this.profession = v)

            if (this.errorMessage !== '') {
              Text(this.errorMessage).fontSize(13).fontColor('#FF4D4F').width('100%').margin({ top: 4 })
            }

            Button(this.isLoading ? '注册中...' : '注 册')
              .width('100%')
              .height(52)
              .backgroundColor('#2F54EB')
              .borderRadius(26)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .shadow({ radius: 12, color: 'rgba(47,84,235,0.3)', offsetY: 4 })
              .onClick(() => this.register())
              .margin({ top: 16, bottom: 40 })
          }
        }
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .padding({ left: 32, right: 32 })
  }
}