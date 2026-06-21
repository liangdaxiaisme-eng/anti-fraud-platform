import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';

interface ChatMessage {
  role: string;  // 'user' | 'ai'
  content: string;
}

@Component
export struct AiChatPage {
  @State messageList: ChatMessage[] = []
  @State inputText: string = ''
  @State isLoading: boolean = false
  @State token: string = ''
  private scroller: Scroller = new Scroller()

  aboutToAppear() {
    // 欢迎消息
    this.messageList.push({
      role: 'ai',
      content: '你好！我是防诈智询助手。\n\n您可以向我描述您遇到的情况，例如：\n"有人自称客服说我的快递丢了要双倍赔偿，要我加QQ，这是诈骗吗？"'
    })
    // 加载用户token
    this.loadToken()
  }

  async loadToken() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      this.token = await prefs.get('token', '') as string
    } catch (err) {
      console.error('加载token失败')
    }
  }

  async sendMessage() {
    if (this.inputText.trim() === '' || this.isLoading) return

    let userMsg = this.inputText.trim()
    this.inputText = ''

    // 添加用户消息
    this.messageList.push({ role: 'user', content: userMsg })
    this.isLoading = true

    // 滚动到底部
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom)
    }, 100)

    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/ai/chat',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + this.token },
          extraData: JSON.stringify({ question: userMsg }),
          connectTimeout: 10000,
          readTimeout: 30000
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.messageList.push({ role: 'ai', content: data['answer'] as string })
        } else {
          this.messageList.push({ role: 'ai', content: '后端AI接口报错：' + (result['message'] as string) })
        }
      } else {
        this.messageList.push({ role: 'ai', content: '请求失败，状态码：' + response.responseCode })
      }
      httpRequest.destroy()
    } catch (err) {
      this.messageList.push({ role: 'ai', content: '网络错误或请求超时。' })
    } finally {
      this.isLoading = false
      setTimeout(() => {
        this.scroller.scrollEdge(Edge.Bottom)
      }, 100)
    }
  }

  @Builder
  MessageItem(msg: ChatMessage) {
    Row() {
      if (msg.role === 'ai') {
        // AI消息 - 高级气泡
        Row({ space: 12 }) {
          Image($r('app.media.ai_avatar')) // 确保你有这个资源，没有就换 logo
            .width(40)
            .height(40)
            .borderRadius(20)
            .objectFit(ImageFit.Cover)

          Text(msg.content)
            .fontSize(15)
            .fontColor('#1A1A1A')
            .lineHeight(24)
            .padding(16)
            .backgroundColor('#FFFFFF')
            // 不规则高级圆角，模拟真实的对话气泡感
            .borderRadius({ topLeft: 4, topRight: 20, bottomLeft: 20, bottomRight: 20 })
            .shadow({ radius: 8, color: 'rgba(0,0,0,0.04)', offsetY: 2 })
            .layoutWeight(1)
        }
        .alignItems(VerticalAlign.Top)
        .width('95%')
      } else {
        // 用户消息 - 高级气泡
        Row({ space: 12 }) {
          Text(msg.content)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .lineHeight(24)
            .padding(16)
            .backgroundColor('#2F54EB') // 群青蓝
            .borderRadius({ topLeft: 20, topRight: 4, bottomLeft: 20, bottomRight: 20 })
            .shadow({ radius: 8, color: 'rgba(47,84,235,0.2)', offsetY: 4 })
            .layoutWeight(1)

          Image($r('app.media.user_avatar')) // 确保你有这个资源
            .width(40)
            .height(40)
            .borderRadius(20)
            .objectFit(ImageFit.Cover)
        }
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Top)
        .width('95%')
        .margin({ left: '5%' })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
  }

  build() {
    Column() {
      // 沉浸式高级头部（避让摄像头挖孔）
      Row() {
        Text('AI 智询')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
      }
      .width('100%')
      .height(60)
      .padding({ left: 24, top: 10 }) // 留出一点顶部安全区
      .backgroundColor('rgba(247, 248, 250, 0.9)')
      .zIndex(1)

      // 聊天列表区域
      List({ scroller: this.scroller }) {
        ForEach(this.messageList, (msg: ChatMessage) => {
          ListItem() {
            this.MessageItem(msg)
          }
        })

        if (this.isLoading) {
          ListItem() {
            Row({ space: 12 }) {
              Image($r('app.media.ai_avatar'))
                .width(40)
                .height(40)
                .borderRadius(20)

              Text('正在分析骗局特征...')
                .fontSize(14)
                .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                .backgroundColor('#FFFFFF')
                .borderRadius({ topLeft: 4, topRight: 20, bottomLeft: 20, bottomRight: 20 })
                .fontColor('#8C939D')
            }
            .padding({ left: 20, right: 20, top: 12, bottom: 12 })
          }
        }
      }
      .layoutWeight(1)

      // 现代悬浮输入区
      Row({ space: 12 }) {
        TextInput({ placeholder: '描述您遇到的情况...', text: this.inputText })
          .layoutWeight(1)
          .height(48)
          .backgroundColor('#F0F2F5')
          .borderRadius(24) // 纯圆角输入框
          .padding({ left: 20, right: 20 })
          .onChange((value: string) => {
            this.inputText = value
          })
          .onSubmit(() => {
            this.sendMessage()
          })

        // 发送按钮随输入状态改变颜色
        Button('发送')
          .width(72)
          .height(48)
          .backgroundColor(this.inputText.trim() !== '' ? '#2F54EB' : '#D9D9D9')
          .borderRadius(24)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .animation({ duration: 200 })
          .onClick(() => {
            this.sendMessage()
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 16, color: 'rgba(0,0,0,0.04)', offsetY: -4 }) // 顶部悬浮阴影
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}