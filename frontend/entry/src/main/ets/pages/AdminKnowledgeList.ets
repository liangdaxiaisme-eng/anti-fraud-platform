import router from '@ohos.router';
import http from '@ohos.net.http';
import data_preferences from '@ohos.data.preferences';
import promptAction from '@ohos.promptAction';
import { API_BASE_URL } from '../common/Config';

interface KnowledgeItem {
  id: number;
  title: string;
  content: string;
  category: string;
  keywords: string;
  status: number;
  createdAt: string;
}

interface KnowledgeForm {
  title: string;
  content: string;
  category: string;
  keywords: string;
}

@Entry
@Component
struct AdminKnowledgeListPage {
  @State list: KnowledgeItem[] = []
  @State isLoading: boolean = true
  @State showEditDialog: boolean = false
  @State isEditing: boolean = false
  @State editId: number = 0
  @State formTitle: string = ''
  @State formContent: string = ''
  @State formCategory: string = ''
  @State formKeywords: string = ''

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
        API_BASE_URL + '/admin/knowledge/list?page=1&size=50',
        {
          method: http.RequestMethod.GET,
          header: { 'Authorization': `Bearer ${token}` }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          let data = result['data'] as Record<string, Object>;
          this.list = data['content'] as KnowledgeItem[];
        } else {
          this.showToast('加载失败: ' + (result['message'] as string))
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('网络请求异常')
    } finally {
      this.isLoading = false
    }
  }

  resetForm() {
    this.isEditing = false
    this.editId = 0
    this.formTitle = ''
    this.formContent = ''
    this.formCategory = ''
    this.formKeywords = ''
  }

  openCreate() {
    this.resetForm()
    this.showEditDialog = true
  }

  openEdit(item: KnowledgeItem) {
    this.isEditing = true
    this.editId = item.id
    this.formTitle = item.title
    this.formContent = item.content
    this.formCategory = item.category || ''
    this.formKeywords = item.keywords || ''
    this.showEditDialog = true
  }

  async saveKnowledge() {
    if (!this.formTitle.trim() || !this.formContent.trim()) {
      this.showToast('标题和内容不能为空')
      return
    }

    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string

      let body: KnowledgeForm = {
        title: this.formTitle,
        content: this.formContent,
        category: this.formCategory,
        keywords: this.formKeywords
      }

      let httpRequest = http.createHttp()
      let url = this.isEditing
        ? API_BASE_URL + `/admin/knowledge/${this.editId}`
        : API_BASE_URL + '/admin/knowledge'
      let method = this.isEditing ? http.RequestMethod.PUT : http.RequestMethod.POST

      let response = await httpRequest.request(url, {
        method: method,
        header: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
        extraData: JSON.stringify(body)
      })

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast(this.isEditing ? '更新成功' : '新增成功')
          this.showEditDialog = false
          this.loadData()
        } else {
          this.showToast(result['message'] as string)
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('操作失败')
    }
  }

  async deleteKnowledge(id: number) {
    try {
      let prefs = await data_preferences.getPreferences(getContext(this), 'user_prefs')
      let token = await prefs.get('token', '') as string

      let httpRequest = http.createHttp()
      let response = await httpRequest.request(
        API_BASE_URL + `/admin/knowledge/${id}`,
        {
          method: http.RequestMethod.DELETE,
          header: { 'Authorization': `Bearer ${token}` }
        }
      )

      if (response.responseCode === 200) {
        let result = JSON.parse(response.result as string) as Record<string, Object>;
        if (result['code'] as number === 200) {
          this.showToast('删除成功')
          this.loadData()
        } else {
          this.showToast(result['message'] as string)
        }
      }
      httpRequest.destroy()
    } catch (err) {
      this.showToast('删除失败')
    }
  }

  showToast(message: string): void {
    try {
      promptAction.showToast({ message: message, duration: 2000, bottom: 100 })
    } catch (e) {}
  }

  build() {
    Column() {
      // 头部导航
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.back')).width(24).height(24).onClick(() => router.back())
          Text('AI知识库管理').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
        }
        Text('新增知识')
          .fontSize(14).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
          .backgroundColor('#52C41A').padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(16)
          .onClick(() => this.openCreate())
      }
      .width('100%').height(60).padding({ left: 20, right: 20, top: 10 })
      .justifyContent(FlexAlign.SpaceBetween).backgroundColor('#FFFFFF').zIndex(1)

      if (this.isLoading) {
        LoadingProgress().width(40).height(40).margin({ top: 100 })
      } else if (this.list.length === 0) {
        Column({ space: 16 }) {
          Text('暂无知识库数据').fontSize(15).fontColor('#8C939D')
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.list, (item: KnowledgeItem) => {
            ListItem() {
              Column({ space: 12 }) {
                // 分类标签 + 标题
                Row({ space: 8 }) {
                  if (item.category) {
                    Text(item.category)
                      .fontSize(11).fontColor('#2F54EB')
                      .backgroundColor('#F0F5FF')
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .borderRadius(4)
                  }
                  Text(item.title)
                    .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                }
                .width('100%')

                // 内容预览
                Text(item.content)
                  .fontSize(14).fontColor('#666666')
                  .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')

                // 关键词
                if (item.keywords) {
                  Text('关键词: ' + item.keywords)
                    .fontSize(12).fontColor('#8C939D')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                }

                // 操作按钮
                Row({ space: 16 }) {
                  Text('编辑').fontSize(14).fontColor('#1890FF')
                    .onClick(() => this.openEdit(item))
                  Text('删除').fontSize(14).fontColor('#FF4D4F')
                    .onClick(() => this.deleteKnowledge(item.id))
                }
                .width('100%').justifyContent(FlexAlign.End)
              }
              .width('100%').padding(16).backgroundColor('#FFFFFF').borderRadius(12)
              .shadow({ radius: 8, color: 'rgba(0,0,0,0.03)', offsetY: 2 })
            }
            .padding({ left: 16, right: 16 })
          })
        }
        .padding({ top: 16, bottom: 40 }).layoutWeight(1)
      }

      // 编辑弹窗（简单的全屏覆盖）
      if (this.showEditDialog) {
        Column() {
          // 弹窗头部
          Row() {
            Text('取消').fontSize(15).fontColor('#8C939D')
              .onClick(() => { this.showEditDialog = false })
            Text(this.isEditing ? '编辑知识' : '新增知识')
              .fontSize(17).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('保存').fontSize(15).fontColor('#2F54EB').fontWeight(FontWeight.Medium)
              .onClick(() => this.saveKnowledge())
          }
          .width('100%').height(56).padding({ left: 20, right: 20 })
          .justifyContent(FlexAlign.SpaceBetween).backgroundColor('#FFFFFF')

          Scroll() {
            Column({ space: 16 }) {
              // 标题
              Column({ space: 8 }) {
                Text('标题 *').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                TextInput({ placeholder: '请输入知识标题', text: this.formTitle })
                  .width('100%').height(48).backgroundColor('#F7F8FA').borderRadius(10).padding({ left: 16 })
                  .onChange((v) => this.formTitle = v)
              }

              // 分类
              Column({ space: 8 }) {
                Text('分类').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                TextInput({ placeholder: '如：常见诈骗、防骗技巧', text: this.formCategory })
                  .width('100%').height(48).backgroundColor('#F7F8FA').borderRadius(10).padding({ left: 16 })
                  .onChange((v) => this.formCategory = v)
              }

              // 关键词
              Column({ space: 8 }) {
                Text('关键词').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                Text('用逗号分隔，便于搜索匹配').fontSize(12).fontColor('#8C939D')
                TextInput({ placeholder: '刷单,兼职,返利,垫付', text: this.formKeywords })
                  .width('100%').height(48).backgroundColor('#F7F8FA').borderRadius(10).padding({ left: 16 })
                  .onChange((v) => this.formKeywords = v)
              }

              // 内容
              Column({ space: 8 }) {
                Text('知识内容 *').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#333')
                TextArea({ placeholder: '请输入详细的知识内容...', text: this.formContent })
                  .width('100%').height(250).backgroundColor('#F7F8FA').borderRadius(10).padding(12)
                  .onChange((v) => this.formContent = v)
              }
            }
            .padding(20)
          }
          .layoutWeight(1).backgroundColor('#FFFFFF')
        }
        .width('100%').height('100%').backgroundColor('#FFFFFF')
        .position({ x: 0, y: 0 })
        .zIndex(100)
      }
    }
    .width('100%').height('100%').backgroundColor('#F7F8FA')
  }
}
