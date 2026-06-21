import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';

@Entry
@Component
struct LoginPage {
  @State username: string = ''
  @State password: string = ''
  @State isLoading: boolean = false
  @State errorMessage: string = ''

  async login() {
    if (this.username.trim() === '' || this.password.trim() === '') {
      this.errorMessage = '账号和密码不能为空'
      return
    }

    this.isLoading = true
    this.errorMessage = ''

    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/auth/login',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ username: this.username, password: this.password }),
          connectTimeout: 5000
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
          await prefs.put('token', data['token'] as string)
          await prefs.put('user', JSON.stringify(data['user']))
          await prefs.flush()
          router.replaceUrl({ url: 'pages/Index' }).catch(() => {})
        } else {
          this.errorMessage = result['message'] as string
        }
      } else {
        this.errorMessage = '网络请求失败'
      }
      httpRequest.destroy()
    } catch (err) {
      this.errorMessage = '网络连接异常，请检查网络'
    } finally {
      this.isLoading = false
    }
  }

  build() {
    Column() {
      // 沉浸式留白头部
      Column({ space: 8 }) {
        Text('欢迎回来')
          .fontSize(32)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#1A1A1A')

        Text('登录防诈宣传平台，守护财产安全')
          .fontSize(15)
          .fontColor('#8C939D')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .margin({ top: 80, bottom: 48 })

      // 现代输入表单
      Column({ space: 24 }) {
        TextInput({ placeholder: '请输入用户名', text: this.username })
          .width('100%')
          .height(56)
          .backgroundColor('#F0F2F5') // 柔和的浅灰底色代替边框
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          .onChange((v) => this.username = v)

        TextInput({ placeholder: '请输入密码', text: this.password })
          .width('100%')
          .height(56)
          .type(InputType.Password)
          .backgroundColor('#F0F2F5')
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          .onChange((v) => this.password = v)

        if (this.errorMessage !== '') {
          Text(this.errorMessage)
            .fontSize(13)
            .fontColor('#FF4D4F')
            .width('100%')
            .textAlign(TextAlign.Start)
            .animation({ duration: 300 })
        }

        Button(this.isLoading ? '登录中...' : '登 录')
          .width('100%')
          .height(52)
          .backgroundColor('#2F54EB') // 品牌主色
          .borderRadius(26)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .shadow({ radius: 12, color: 'rgba(47,84,235,0.3)', offsetY: 4 })
          .onClick(() => this.login())
          .margin({ top: 12 })

        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor('#8C939D')
          Text('立即注册')
            .fontSize(14)
            .fontColor('#2F54EB')
            .fontWeight(FontWeight.Medium)
            .onClick(() => router.pushUrl({ url: 'pages/RegisterPage' }).catch(()=>{}))
        }
        .margin({ top: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .padding({ left: 32, right: 32 })
  }
}