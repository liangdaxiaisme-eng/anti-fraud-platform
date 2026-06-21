import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';

interface UserItem {
  id: number;
  username: string;
  nickname: string;
  role: number;
  status: number;
  createdAt: string;
}

@Entry
@Component
struct AdminUserListPage {
  @State list: UserItem[] = []
  @State isLoading: boolean = true

  aboutToAppear() {
    this.loadData()
  }

  async loadData() {
    this.isLoading = true
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string

      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        'http://10.224.50.7:8080/api/user/list?page=1&size=50',
        { method: http.RequestMethod.GET, header: { 'Authorization': `Bearer ${token}` } }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.list = data['content'] as UserItem[];
        } else {
          this.showToast('业务报错: ' + (result['message'] as string))
        }
      } else {
        this.showToast('HTTP请求失败，状态码: ' + response.responseCode)
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('网络请求异常: ' + JSON.stringify(err))
    } finally {
      this.isLoading = false
    }
  }

  showToast(message: string): void {
    try { promptAction.showToast({ message: message, duration: 3000, bottom: 100 }) } catch (e) {}
  }

  build() {
    Column() {
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
          Text('用户管理').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
        }
      }
      .width('100%').height(60).padding({ left: 20, right: 20, top: 10 })
      .backgroundColor('#FFFFFF').zIndex(1)

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        // 【核心修复】补齐空白状态
        Column({ space: 16 }) {
          Text('暂无用户数据或接口未连通')
            .fontSize(15)
            .fontColor('#8C939D')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.list, (item: UserItem) => {
            ListItem() {
              Row({ space: 12 }) {
                Image($r('app.media.default_avatar')).width(48).height(48).borderRadius(24)

                Column({ space: 6 }) {
                  Row({ space: 8 }) {
                    Text(item.nickname || item.username).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
                    if (item.role === 1) {
                      Text('管理员').fontSize(10).fontColor('#EB2F96').backgroundColor('#FFF0F6').padding({ left: 4, right: 4, top: 2, bottom: 2 }).borderRadius(4)
                    }
                  }
                  Text(`账号: ${item.username}`).fontSize(13).fontColor('#8C939D')
                }
                .layoutWeight(1).alignItems(HorizontalAlign.Start)

                Text(item.status === 1 ? '封禁' : '解封')
                  .fontSize(14)
                  .fontColor(item.status === 1 ? '#FF4D4F' : '#52C41A')
                  .onClick((): void => { this.showToast('状态更新开发中...') })
              }
              .width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(12)
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
            }
            .padding({ left: 16, right: 16 })
          })
        }
        .padding({ top: 16, bottom: 40 }).layoutWeight(1)
      }
    }
    .width('100%').height('100%').backgroundColor('#F7F8FA')
  }
}