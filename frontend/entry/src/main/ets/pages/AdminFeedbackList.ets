import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';
import { API_BASE_URL } from '../common/Config';

interface FeedbackItem {
  id: number;
  content: string;
  reply: string | null;
  status: number;
  createdAt: string;
}

@Entry
@Component
struct AdminFeedbackListPage {
  @State pendingList: FeedbackItem[] = []
  @State repliedList: FeedbackItem[] = []
  @State isLoading: boolean = true
  @State currentTab: number = 0 // 0=待处理, 1=已回复
  @State showReplyDialog: boolean = false
  @State currentId: number = 0
  @State replyContent: string = ''
  @State token: string = ''

  async aboutToAppear() {
    await this.loadToken()
    this.loadData()
  }

  async loadToken() {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      this.token = await prefs.get('token', '') as string
      console.info('feedback token获取结果: ' + (this.token ? '长度=' + this.token.length : '空'))
    } catch (e) {
      console.error('loadToken异常: ' + JSON.stringify(e))
    }
  }

  async loadData() {
    this.isLoading = true
    try {
      // 加载待处理反馈
      let httpRequest = http.createHttp()
      let response1 = await httpRequest.request(
        API_BASE_URL + '/feedback/admin/list?page=1&size=50&status=0',
        { method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + this.token } }
      )

      if (response1.responseCode === 200) {
        let result = JSON.parse(response1.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.pendingList = data['content'] as FeedbackItem[];
        }
      }

      // 加载已回复反馈
      let response2 = await httpRequest.request(
        API_BASE_URL + '/feedback/admin/list?page=1&size=50&status=1',
        { method: http.RequestMethod.GET, header: { 'Authorization': 'Bearer ' + this.token } }
      )

      if (response2.responseCode === 200) {
        let result = JSON.parse(response2.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.repliedList = data['content'] as FeedbackItem[];
        }
      }

      httpRequest.destroy()
    } catch (err) {
      this.showToast('数据加载异常')
    } finally {
      this.isLoading = false
    }
  }

  openReply(item: FeedbackItem) {
    this.currentId = item.id
    this.replyContent = item.reply || ''
    this.showReplyDialog = true
  }

  async submitReply() {
    if (!this.replyContent.trim()) {
      this.showToast('回复内容不能为空')
      return
    }

    try {
      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + '/feedback/admin/reply/' + this.currentId,
        {
          method: http.RequestMethod.POST,
          header: { 'Authorization': 'Bearer ' + this.token, 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ reply: this.replyContent })
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast('回复成功')
          this.showReplyDialog = false
          this.loadData()
        } else {
          this.showToast('回复失败: ' + (result['message'] as string))
        }
      } else {
        this.showToast('请求失败，状态码: ' + response.responseCode)
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('回复失败')
    }
  }

  showToast(message: string): void {
    try { promptAction.showToast({ message: message, duration: 3000, bottom: 100 }) } catch (e) {}
  }

  @Builder FeedbackCard(item: FeedbackItem) {
    Column({ space: 12 }) {
      // 状态和时间
      Row() {
        Text(item.status === 0 ? '待处理' : '已回复')
          .fontSize(12).fontWeight(FontWeight.Bold)
          .fontColor(item.status === 0 ? '#FA541C' : '#52C41A')
          .backgroundColor(item.status === 0 ? '#FFF2E8' : '#F6FFED')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(4)

        Text(item.createdAt?.substring(0, 16) || '').fontSize(12).fontColor('#B0B8C8')
      }
      .width('100%').justifyContent(FlexAlign.SpaceBetween)

      // 反馈内容
      Text(item.content).fontSize(15).fontColor('#1A1A1A').lineHeight(22).width('100%')

      // 回复内容
      if (item.reply) {
        Column({ space: 4 }) {
          Text('官方回复:').fontSize(12).fontColor('#8C939D')
          Text(item.reply).fontSize(14).fontColor('#333333').lineHeight(20)
        }
        .width('100%')
        .padding(12).backgroundColor('#F6FFED').borderRadius(8)
      }

      // 回复按钮
      Row() {
        Text(item.status === 0 ? '立即回复' : '修改回复')
          .fontSize(14).fontColor('#FFFFFF')
          .backgroundColor('#1890FF')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .borderRadius(6)
          .onClick(() => this.openReply(item))
      }
      .width('100%').justifyContent(FlexAlign.End)
    }
    .width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(12)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
  }

  build() {
    Column() {
      // 状态栏占位
      Row().width('100%').height(40).backgroundColor('#FFFFFF')

      // 头部导航
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
          Text('反馈处理中心').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
        }
      }
      .width('100%').height(50).padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      // Tab 切换
      Row() {
        Column() {
          Text('待处理')
            .fontSize(15)
            .fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === 0 ? '#2F54EB' : '#666666')
          if (this.currentTab === 0) {
            Divider().color('#2F54EB').strokeWidth(2).width(40).margin({ top: 4 })
          }
        }
        .layoutWeight(1).height(44).justifyContent(FlexAlign.Center)
        .onClick(() => { this.currentTab = 0 })

        Column() {
          Text('已回复')
            .fontSize(15)
            .fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === 1 ? '#2F54EB' : '#666666')
          if (this.currentTab === 1) {
            Divider().color('#2F54EB').strokeWidth(2).width(40).margin({ top: 4 })
          }
        }
        .layoutWeight(1).height(44).justifyContent(FlexAlign.Center)
        .onClick(() => { this.currentTab = 1 })
      }
      .width('100%').backgroundColor('#FFFFFF')
      .border({ width: { bottom: 1 }, color: '#F0F2F5' })

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else {
        // 待处理列表
        if (this.currentTab === 0) {
          if (this.pendingList.length === 0) {
            Column({ space: 16 }) {
              Text('暂无待处理反馈').fontSize(15).fontColor('#8C939D')
            }
            .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
          } else {
            List({ space: 12 }) {
              ForEach(this.pendingList, (item: FeedbackItem) => {
                ListItem() {
                  this.FeedbackCard(item)
                }
                .padding({ left: 16, right: 16 })
              })
            }
            .padding({ top: 16, bottom: 40 }).layoutWeight(1)
          }
        }

        // 已回复列表
        if (this.currentTab === 1) {
          if (this.repliedList.length === 0) {
            Column({ space: 16 }) {
              Text('暂无已回复反馈').fontSize(15).fontColor('#8C939D')
            }
            .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
          } else {
            List({ space: 12 }) {
              ForEach(this.repliedList, (item: FeedbackItem) => {
                ListItem() {
                  this.FeedbackCard(item)
                }
                .padding({ left: 16, right: 16 })
              })
            }
            .padding({ top: 16, bottom: 40 }).layoutWeight(1)
          }
        }
      }

      // 回复弹窗
      if (this.showReplyDialog) {
        Column() {
          // 状态栏占位
          Row().width('100%').height(40).backgroundColor('#FFFFFF')

          // 弹窗头部
          Row() {
            Text('取消').fontSize(15).fontColor('#8C939D')
              .onClick(() => { this.showReplyDialog = false })
            Text('回复反馈').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('提交').fontSize(15).fontColor('#2F54EB').fontWeight(FontWeight.Medium)
              .onClick(() => this.submitReply())
          }
          .width('100%').height(50).padding({ left: 20, right: 20 })
          .justifyContent(FlexAlign.SpaceBetween).backgroundColor('#FFFFFF')

          Divider().color('#F0F2F5').strokeWidth(1)

          // 回复内容
          Column({ space: 8 }) {
            Text('回复内容').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
            TextArea({ placeholder: '请输入回复内容...', text: this.replyContent })
              .width('100%')
              .height(200)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .onChange((v: string) => this.replyContent = v)
          }
          .width('100%')
          .padding(20)
          .layoutWeight(1)
          .backgroundColor('#FFFFFF')
        }
        .width('100%').height('100%').backgroundColor('#FFFFFF')
        .position({ x: 0, y: 0 })
        .zIndex(100)
      }
    }
    .width('100%').height('100%').backgroundColor('#F7F8FA')
  }
}
