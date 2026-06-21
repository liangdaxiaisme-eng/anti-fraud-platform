import router from '@ohos.router';
import data_preferences from '@ohos.data.preferences';

interface UserInfo {
  id: number;
  username: string;
  nickname: string;
  avatar: string;
  profession: string;
  role: number;
}

@Component
export struct MinePage {
  @State userInfo: UserInfo | null = null
  @State isLoggedIn: boolean = false

  aboutToAppear() {
    this.checkLogin()
  }

  async checkLogin() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string
      let userStr = await prefs.get('user', '') as string
      if (token !== '' && userStr !== '') {
        this.isLoggedIn = true
        this.userInfo = JSON.parse(userStr) as UserInfo;
      }
    } catch (err) {}
  }

  async logout() {
    let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
    await prefs.clear()
    await prefs.flush()
    this.isLoggedIn = false
    this.userInfo = null
    router.replaceUrl({ url: 'pages/LoginPage' }).catch(() => {})
  }

  build() {
    Column() {
      // 沉浸式渐变背景头部
      Stack({ alignContent: Alignment.Top }) {
        Column()
          .width('100%')
          .height(220)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [['#597EF7', 0], ['#2F54EB', 1]] // 动感的蓝紫渐变
          })

        Row({ space: 20 }) {
          Image(this.userInfo?.avatar || $r('app.media.default_avatar'))
            .width(72)
            .height(72)
            .borderRadius(36)
            .borderWidth(2)
            .borderColor('#FFFFFF') // 白边勾勒，提升质感

          Column({ space: 8 }) {
            Text(this.isLoggedIn ? (this.userInfo?.nickname || this.userInfo?.username) : '未登录，点击登录')
              .fontSize(22)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
              .onClick(() => {
                if (!this.isLoggedIn) router.pushUrl({ url: 'pages/LoginPage' }).catch(()=>{})
              })

            if (this.isLoggedIn && this.userInfo?.profession) {
              Text(this.userInfo.profession)
                .fontSize(13)
                .fontColor('#FFFFFF')
                .opacity(0.8)
                .backgroundColor('rgba(255,255,255,0.2)')
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .borderRadius(12)
            }
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 60 }) // 留出状态栏高度
      }
      .width('100%')
      .height(220)

      // 悬浮功能卡片
      Column() {
        this.MenuItem('我的反馈', () => router.pushUrl({ url: 'pages/MyFeedback' }).catch(()=>{}))
        this.MenuDivider()
        this.MenuItem('咨询历史', () => router.pushUrl({ url: 'pages/AiHistory' }).catch(()=>{}))

        if (this.userInfo?.role === 1) {
          this.MenuDivider()
          this.MenuItem('管理后台', () => router.pushUrl({ url: 'pages/AdminDashboard' }).catch(()=>{}))
        }
      }
      .width('90%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({ radius: 20, color: 'rgba(47,84,235,0.08)', offsetY: 8 })
      .margin({ top: -40 }) // 负边距，向上穿插覆盖背景图
      .padding({ top: 8, bottom: 8 })

      // 退出登录独立卡片
      if (this.isLoggedIn) {
        Column() {
          Text('退出登录')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FF4D4F')
        }
        .width('90%')
        .height(56)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .justifyContent(FlexAlign.Center)
        .margin({ top: 24 })
        .shadow({ radius: 12, color: 'rgba(0,0,0,0.03)', offsetY: 4 })
        .onClick(() => this.logout())
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder MenuDivider() {
    Divider().color('#F0F2F5').strokeWidth(1).margin({ left: 20, right: 20 })
  }

  @Builder MenuItem(title: string, onClick: () => void) {
    Row() {
      Text(title).fontSize(16).fontColor('#1A1A1A').fontWeight(FontWeight.Medium)
      // 现代设计的极简指示器，代替笨重的图片
      Text('›').fontSize(24).fontColor('#D9D9D9').margin({ top: -4 })
    }
    .width('100%')
    .height(56)
    .padding({ left: 20, right: 20 })
    .justifyContent(FlexAlign.SpaceBetween)
    .onClick(onClick)
  }
}